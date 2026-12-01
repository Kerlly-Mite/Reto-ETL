-- =====================================================================
-- Validaciones con SQL INDEPENDIENTE (solo usa la tabla libros_escenario, sin vistas ni fn_decision).
-- Regla original: rating_ol >= 4.0 AND precio <= 35.0  (valoración mínima y precio máximo)
-- Ejecutar:  docker exec -i bi-libros-db psql -U postgres -d reto_etl < database/validaciones.sql
-- =====================================================================

-- V1-V5 · Los cinco KPI por escenario (deben coincidir con /api/kpis y v_kpi_escenario)
SELECT escenario,
       COUNT(*)                                                         AS libros_totales,
       COUNT(*) FILTER (WHERE estado = 'evaluable')                     AS evaluables,           -- KPI 1
       COUNT(*) FILTER (WHERE rating_ol >= 4.0 AND precio <= 35.0)      AS priorizados,          -- KPI 2
       ROUND(100.0 * COUNT(*) FILTER (WHERE rating_ol >= 4.0 AND precio <= 35.0)
             / NULLIF(COUNT(*) FILTER (WHERE estado = 'evaluable'), 0), 1) AS pct_cumplimiento,  -- KPI 3
       ROUND(AVG(rating_ol) FILTER (WHERE rating_ol >= 4.0 AND precio <= 35.0)::numeric, 2) AS valoracion_media, -- KPI 4
       ROUND(SUM(precio)    FILTER (WHERE rating_ol >= 4.0 AND precio <= 35.0)::numeric, 2) AS inversion_total   -- KPI 5
FROM libros_escenario
GROUP BY escenario
ORDER BY escenario;

-- V6 · Escenario 2: libros que ENTRAN respecto al base (esperado: And Then There Were None)
SELECT c.titulo, b.precio AS precio_base, c.precio AS precio_cambio
FROM libros_escenario c
JOIN libros_escenario b ON b.book_id = c.book_id AND b.escenario = 'base'
WHERE c.escenario = 'cambio_decision'
  AND c.rating_ol >= 4.0 AND c.precio <= 35.0
  AND NOT (b.rating_ol >= 4.0 AND b.precio <= 35.0);

-- V6b · Escenario 2: libros que SALEN (esperado: ninguno)
SELECT c.titulo
FROM libros_escenario c
JOIN libros_escenario b ON b.book_id = c.book_id AND b.escenario = 'base'
WHERE c.escenario = 'cambio_decision'
  AND NOT (c.rating_ol >= 4.0 AND c.precio <= 35.0)
  AND (b.rating_ol >= 4.0 AND b.precio <= 35.0);

-- V7 · Escenario 3: filas cuyo valor difiere del base (esperado: 0 filas -> la decisión se conserva)
SELECT d.titulo
FROM libros_escenario d
JOIN libros_escenario b ON b.book_id = d.book_id AND b.escenario = 'base'
WHERE d.escenario = 'duplicado'
  AND (d.precio IS DISTINCT FROM b.precio OR d.rating_ol IS DISTINCT FROM b.rating_ol);

-- V8 · Simulador: umbrales 3.8 y £40 sobre el escenario base (esperado: 20 seleccionados, 8 entran, 0 salen, £494.27)
SELECT COUNT(*) FILTER (WHERE rating_ol >= 3.8 AND precio <= 40.0)                         AS seleccion_simulada,
       COUNT(*) FILTER (WHERE rating_ol >= 3.8 AND precio <= 40.0
                          AND NOT (rating_ol >= 4.0 AND precio <= 35.0))                   AS entran,
       COUNT(*) FILTER (WHERE NOT (rating_ol >= 3.8 AND precio <= 40.0)
                          AND (rating_ol >= 4.0 AND precio <= 35.0))                       AS salen,
       ROUND(SUM(precio) FILTER (WHERE rating_ol >= 3.8 AND precio <= 40.0)::numeric, 2)   AS inversion
FROM libros_escenario WHERE escenario = 'base';

-- V9 · Filtros: categoría Mystery en el escenario base (esperado: 32 libros, 7 priorizados)
SELECT COUNT(*) AS libros,
       COUNT(*) FILTER (WHERE rating_ol >= 4.0 AND precio <= 35.0) AS priorizados
FROM libros_escenario WHERE escenario = 'base' AND categoria = 'Mystery';

-- V10 · Selección sin resultados: precio desde £900 (esperado: 0 filas)
SELECT COUNT(*) AS libros FROM libros_escenario WHERE escenario = 'base' AND precio >= 900;
