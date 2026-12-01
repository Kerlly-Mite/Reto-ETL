-- =====================================================================
-- Capa analítica del dashboard "Libros para una librería con presupuesto limitado"
-- Fuente: tabla libros_escenario (resultado del Reto ETL, cargada desde datos.sql)
-- Granularidad de libros_escenario: 1 fila por (escenario, book_id).
-- Esta capa NO modifica libros_escenario: solo crea tablas auxiliares, una función y vistas.
-- =====================================================================

-- 1) Regla de decisión original (umbrales definidos en el ETL)
CREATE TABLE IF NOT EXISTS regla_original (
    id          SMALLINT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    rating_min  DOUBLE PRECISION NOT NULL,   -- valoración mínima (escala 1-5, Open Library)
    precio_max  DOUBLE PRECISION NOT NULL    -- precio máximo en libras (£)
);
INSERT INTO regla_original (id, rating_min, precio_max) VALUES (1, 4.0, 35.0)
ON CONFLICT (id) DO NOTHING;

-- 2) Descripción de los escenarios (son variantes independientes, no periodos de tiempo)
CREATE TABLE IF NOT EXISTS escenario_info (
    escenario    TEXT PRIMARY KEY,
    nombre       TEXT NOT NULL,
    descripcion  TEXT NOT NULL,
    orden        SMALLINT NOT NULL
);
INSERT INTO escenario_info (escenario, nombre, descripcion, orden) VALUES
 ('base',            'Escenario 1 · Base',
  'Resultado de las fuentes originales con la regla de decisión inicial.', 1),
 ('cambio_decision', 'Escenario 2 · Cambio que altera la decisión',
  'Se editó el precio de un libro (And Then There Were None: £35.01 a £34.00) y el resultado cambia.', 2),
 ('duplicado',       'Escenario 3 · Cambio que conserva la decisión',
  'Se duplicó un registro (Tastes Like Fear) y, tras la limpieza del ETL, el resultado no cambia.', 3)
ON CONFLICT (escenario) DO NOTHING;

-- 3) Metadatos de los datos (para mostrar la última actualización en el dashboard)
CREATE TABLE IF NOT EXISTS datos_metadata (
    clave  TEXT PRIMARY KEY,
    valor  TEXT NOT NULL
);
INSERT INTO datos_metadata (clave, valor) VALUES
 ('ultima_carga', to_char(now(), 'YYYY-MM-DD HH24:MI')),
 ('fuente_a',     'books.toscrape.com (web scraping)'),
 ('fuente_b',     'Open Library API (JSON)')
ON CONFLICT (clave) DO NOTHING;

-- 4) Función de decisión parametrizable (la usa el simulador; NO modifica datos)
--    cumple_regla = valoración >= p_rating Y precio <= p_precio (si no hay valoración: FALSE)
--    prioridad    = posición por indicador DESC (desempate por book_num), solo entre los que cumplen
CREATE OR REPLACE FUNCTION fn_decision(p_rating DOUBLE PRECISION, p_precio DOUBLE PRECISION)
RETURNS TABLE (
    escenario     TEXT,
    book_id       TEXT,
    book_num      INTEGER,
    titulo        TEXT,
    categoria     TEXT,
    precio        DOUBLE PRECISION,
    estrellas_tienda INTEGER,
    rating_ol     DOUBLE PRECISION,
    votos_ol      INTEGER,
    indicador     DOUBLE PRECISION,
    estado        TEXT,
    cumple_regla  BOOLEAN,
    prioridad     BIGINT
)
LANGUAGE sql STABLE AS $$
    WITH ev AS (
        SELECT l.*,
               COALESCE(l.rating_ol >= p_rating AND l.precio <= p_precio, FALSE) AS cumple
        FROM libros_escenario l
    )
    SELECT ev.escenario, ev.book_id, ev.book_num, ev.titulo, ev.categoria, ev.precio,
           ev.estrellas_tienda, ev.rating_ol, ev.votos_ol, ev.indicador, ev.estado,
           ev.cumple,
           CASE WHEN ev.cumple
                THEN ROW_NUMBER() OVER (PARTITION BY ev.escenario, ev.cumple
                                        ORDER BY ev.indicador DESC, ev.book_num)
           END
    FROM ev;
$$;

-- 5) Decisión con los umbrales originales (base de KPI, gráficos y tabla de detalle)
CREATE OR REPLACE VIEW v_decision_original AS
SELECT d.*
FROM regla_original r,
     LATERAL fn_decision(r.rating_min, r.precio_max) d;

-- 6) KPI por escenario (umbrales originales)
CREATE OR REPLACE VIEW v_kpi_escenario AS
WITH k AS (
    SELECT escenario,
           COUNT(*)                                            AS libros_totales,
           COUNT(*) FILTER (WHERE estado = 'evaluable')        AS libros_evaluables,
           COUNT(*) FILTER (WHERE cumple_regla)                AS priorizados,
           AVG(rating_ol) FILTER (WHERE cumple_regla)          AS valoracion_media,
           AVG(precio)    FILTER (WHERE cumple_regla)          AS precio_medio,
           SUM(precio)    FILTER (WHERE cumple_regla)          AS inversion_total
    FROM v_decision_original
    GROUP BY escenario
)
SELECT k.escenario,
       i.nombre,
       k.libros_totales,
       k.libros_evaluables,
       k.priorizados,
       ROUND((100.0 * k.priorizados / NULLIF(k.libros_evaluables, 0))::numeric, 1) AS pct_cumplimiento,
       ROUND(k.valoracion_media::numeric, 2)  AS valoracion_media,
       ROUND(k.precio_medio::numeric, 2)      AS precio_medio,
       ROUND(k.inversion_total::numeric, 2)   AS inversion_total,
       k.priorizados - b.priorizados          AS variacion_vs_base
FROM k
JOIN k b ON b.escenario = 'base'
JOIN escenario_info i ON i.escenario = k.escenario
ORDER BY i.orden;

-- 7) Comparación de cada escenario contra el base (umbrales originales)
--    efecto: entra / sale / cambia_posicion / sin_cambio / no_priorizado
CREATE OR REPLACE VIEW v_comparacion_escenarios AS
SELECT a.escenario            AS escenario_comparado,
       a.book_id,
       a.titulo,
       a.categoria,
       b.precio               AS precio_base,
       a.precio               AS precio_escenario,
       b.indicador            AS indicador_base,
       a.indicador            AS indicador_escenario,
       b.cumple_regla         AS cumple_base,
       a.cumple_regla         AS cumple_escenario,
       b.prioridad            AS prioridad_base,
       a.prioridad            AS prioridad_escenario,
       CASE
         WHEN NOT b.cumple_regla AND a.cumple_regla THEN 'entra'
         WHEN b.cumple_regla AND NOT a.cumple_regla THEN 'sale'
         WHEN b.cumple_regla AND a.cumple_regla AND b.prioridad <> a.prioridad THEN 'cambia_posicion'
         WHEN b.cumple_regla AND a.cumple_regla THEN 'sin_cambio'
         ELSE 'no_priorizado'
       END AS efecto
FROM v_decision_original a
JOIN v_decision_original b ON b.book_id = a.book_id AND b.escenario = 'base'
WHERE a.escenario <> 'base';
