package main

import (
	"context"
	"strconv"
	"time"

	"github.com/gofiber/fiber/v2"
)

// ---------------------------------------------------------------------------------------------
// Salud y metadatos
// ---------------------------------------------------------------------------------------------

// Health comprueba la conexión real con PostgreSQL.
func (h *Handler) Health(c *fiber.Ctx) error {
	if err := h.db.Ping(c.UserContext()); err != nil {
		return fiber.NewError(fiber.StatusServiceUnavailable, "no hay conexión con PostgreSQL")
	}
	return c.JSON(fiber.Map{"estado": "ok", "base_de_datos": "conectada"})
}

// Meta entrega lo necesario para armar los filtros y encabezados: escenarios, regla original,
// categorías, rango de precios y fecha de última actualización de los datos.
func (h *Handler) Meta(c *fiber.Ctx) error {
	ctx := c.UserContext()

	escenarios, err := queryRows(ctx, h.db,
		"SELECT escenario, nombre, descripcion, orden::int AS orden FROM escenario_info ORDER BY orden")
	if err != nil {
		return err
	}
	regla, err := h.reglaOriginal(ctx)
	if err != nil {
		return err
	}
	filasCat, err := queryRows(ctx, h.db, "SELECT DISTINCT categoria FROM libros_escenario ORDER BY categoria")
	if err != nil {
		return err
	}
	categorias := make([]string, 0, len(filasCat))
	for _, f := range filasCat {
		if s, ok := f["categoria"].(string); ok {
			categorias = append(categorias, s)
		}
	}
	var pMin, pMax float64
	if err := h.db.QueryRow(ctx,
		"SELECT MIN(precio)::float8, MAX(precio)::float8 FROM libros_escenario").Scan(&pMin, &pMax); err != nil {
		return err
	}
	filasMeta, err := queryRows(ctx, h.db, "SELECT clave, valor FROM datos_metadata")
	if err != nil {
		return err
	}
	metadata := map[string]string{}
	for _, f := range filasMeta {
		k, _ := f["clave"].(string)
		v, _ := f["valor"].(string)
		metadata[k] = v
	}

	return c.JSON(fiber.Map{
		"escenarios":         escenarios,
		"regla_original":     regla,
		"categorias":         categorias,
		"estados":            []string{"evaluable", "sin_valoracion", "sin_coincidencia"},
		"rango_precio":       fiber.Map{"min": pMin, "max": pMax},
		"ultima_actualizacion": metadata["ultima_carga"],
		"fuentes":            fiber.Map{"a": metadata["fuente_a"], "b": metadata["fuente_b"]},
		"consultado_en":      time.Now().Format("2006-01-02 15:04:05"),
	})
}

// ---------------------------------------------------------------------------------------------
// KPI
// ---------------------------------------------------------------------------------------------

type KPIs struct {
	LibrosTotales   int     `json:"libros_totales"`
	LibrosEvaluables int    `json:"libros_evaluables"`
	Priorizados     int     `json:"priorizados"`
	PctCumplimiento float64 `json:"pct_cumplimiento"`
	ValoracionMedia float64 `json:"valoracion_media"`
	InversionTotal  float64 `json:"inversion_total"`
	VariacionVsBase int     `json:"variacion_vs_base"`
}

const kpiSelect = `
SELECT COUNT(*)::int,
       (COUNT(*) FILTER (WHERE estado = 'evaluable'))::int,
       (COUNT(*) FILTER (WHERE cumple_regla))::int,
       COALESCE(ROUND((100.0 * COUNT(*) FILTER (WHERE cumple_regla)
                       / NULLIF(COUNT(*) FILTER (WHERE estado = 'evaluable'), 0))::numeric, 1), 0)::float8,
       COALESCE(ROUND((AVG(rating_ol) FILTER (WHERE cumple_regla))::numeric, 2), 0)::float8,
       COALESCE(ROUND((SUM(precio) FILTER (WHERE cumple_regla))::numeric, 2), 0)::float8
FROM d`

func (h *Handler) kpis(ctx context.Context, f Filtros) (KPIs, error) {
	var k KPIs
	err := h.db.QueryRow(ctx, coreCTE+kpiSelect, f.args()...).Scan(
		&k.LibrosTotales, &k.LibrosEvaluables, &k.Priorizados,
		&k.PctCumplimiento, &k.ValoracionMedia, &k.InversionTotal)
	return k, err
}

// KPIs devuelve los indicadores del escenario y filtros activos, y la variación frente al base.
func (h *Handler) KPIs(c *fiber.Ctx) error {
	ctx := c.UserContext()
	f, err := h.parseFiltros(c)
	if err != nil {
		return err
	}
	actual, err := h.kpis(ctx, f)
	if err != nil {
		return err
	}
	fb := f
	fb.Escenario = "base"
	base, err := h.kpis(ctx, fb)
	if err != nil {
		return err
	}
	actual.VariacionVsBase = actual.Priorizados - base.Priorizados
	return c.JSON(fiber.Map{"filtros": f, "kpis": actual})
}

// ---------------------------------------------------------------------------------------------
// Gráficos y tabla de detalle
// ---------------------------------------------------------------------------------------------

// Top: barras ordenadas con los libros priorizados (mayor indicador primero).
func (h *Handler) Top(c *fiber.Ctx) error {
	f, err := h.parseFiltros(c)
	if err != nil {
		return err
	}
	limite := 10
	if v := c.Query("limit"); v != "" {
		n, err := strconv.Atoi(v)
		if err != nil || n < 1 || n > 50 {
			return badRequest("limit debe estar entre 1 y 50")
		}
		limite = n
	}
	filas, err := queryRows(c.UserContext(), h.db, coreCTE+`
SELECT book_id, titulo, categoria, precio::float8 AS precio, rating_ol::float8 AS rating_ol,
       indicador::float8 AS indicador, prioridad::int AS prioridad
FROM d WHERE cumple_regla
ORDER BY prioridad
LIMIT $8::int`, f.args(limite)...)
	if err != nil {
		return err
	}
	return c.JSON(fiber.Map{"filtros": f, "datos": filas})
}

// Categorias: composición por categoría (priorizados, no cumplen y sin valoración) para barras apiladas.
func (h *Handler) Categorias(c *fiber.Ctx) error {
	f, err := h.parseFiltros(c)
	if err != nil {
		return err
	}
	filas, err := queryRows(c.UserContext(), h.db, coreCTE+`
SELECT categoria,
       (COUNT(*) FILTER (WHERE cumple_regla))::int                                AS priorizados,
       (COUNT(*) FILTER (WHERE NOT cumple_regla AND estado = 'evaluable'))::int   AS no_cumplen,
       (COUNT(*) FILTER (WHERE estado <> 'evaluable'))::int                       AS sin_valoracion
FROM d
GROUP BY categoria
ORDER BY categoria`, f.args()...)
	if err != nil {
		return err
	}
	return c.JSON(fiber.Map{"filtros": f, "datos": filas})
}

// Dispersion: precio vs. valoración de los libros evaluables, marcando cuáles cumplen la regla.
func (h *Handler) Dispersion(c *fiber.Ctx) error {
	f, err := h.parseFiltros(c)
	if err != nil {
		return err
	}
	filas, err := queryRows(c.UserContext(), h.db, coreCTE+`
SELECT book_id, titulo, categoria, precio::float8 AS precio, rating_ol::float8 AS rating_ol,
       cumple_regla
FROM d WHERE estado = 'evaluable'
ORDER BY book_num`, f.args()...)
	if err != nil {
		return err
	}
	return c.JSON(fiber.Map{
		"filtros": f,
		"umbrales": fiber.Map{"rating_min": f.RatingMin, "precio_max": f.PrecioMax},
		"datos":   filas,
	})
}

// Libros: tabla de detalle con prioridad y clasificación (cumple / no cumple / sin evaluar).
func (h *Handler) Libros(c *fiber.Ctx) error {
	f, err := h.parseFiltros(c)
	if err != nil {
		return err
	}
	filas, err := queryRows(c.UserContext(), h.db, coreCTE+`
SELECT book_id, titulo, categoria, precio::float8 AS precio, estrellas_tienda,
       rating_ol::float8 AS rating_ol, votos_ol, indicador::float8 AS indicador,
       estado, cumple_regla, prioridad::int AS prioridad
FROM d
ORDER BY cumple_regla DESC, prioridad NULLS LAST, book_num`, f.args()...)
	if err != nil {
		return err
	}
	return c.JSON(fiber.Map{"filtros": f, "total": len(filas), "datos": filas})
}

// Libro: ficha de un libro en los tres escenarios (drill-down desde el detalle).
func (h *Handler) Libro(c *fiber.Ctx) error {
	id := c.Params("book_id")
	filas, err := queryRows(c.UserContext(), h.db, `
SELECT escenario, book_id, titulo, categoria, precio::float8 AS precio, estrellas_tienda,
       rating_ol::float8 AS rating_ol, votos_ol, indicador::float8 AS indicador, estado,
       cumple_regla, prioridad::int AS prioridad
FROM v_decision_original
WHERE book_id = $1
ORDER BY escenario`, id)
	if err != nil {
		return err
	}
	if len(filas) == 0 {
		return fiber.NewError(fiber.StatusNotFound, "libro no encontrado")
	}
	return c.JSON(fiber.Map{"book_id": id, "escenarios": filas})
}

// ---------------------------------------------------------------------------------------------
// Comparación de escenarios
// ---------------------------------------------------------------------------------------------

// Comparacion contrasta un escenario con el base: KPI de los tres escenarios, resumen de efectos,
// libros afectados (entran / salen / cambian de posición) y los datos de entrada que explican la diferencia.
func (h *Handler) Comparacion(c *fiber.Ctx) error {
	ctx := c.UserContext()
	esc := c.Query("escenario", "cambio_decision")
	if esc == "base" {
		return badRequest("elija un escenario distinto del base para compararlo")
	}
	ok, err := h.escenarioExiste(ctx, esc)
	if err != nil {
		return err
	}
	if !ok {
		return badRequest("escenario %q no existe", esc)
	}

	kpis, err := queryRows(ctx, h.db, `
SELECT escenario, nombre, libros_totales::int AS libros_totales, libros_evaluables::int AS libros_evaluables,
       priorizados::int AS priorizados, pct_cumplimiento::float8 AS pct_cumplimiento,
       valoracion_media::float8 AS valoracion_media, precio_medio::float8 AS precio_medio,
       inversion_total::float8 AS inversion_total, variacion_vs_base::int AS variacion_vs_base
FROM v_kpi_escenario`)
	if err != nil {
		return err
	}
	resumen, err := queryRows(ctx, h.db, `
SELECT efecto, COUNT(*)::int AS libros
FROM v_comparacion_escenarios
WHERE escenario_comparado = $1
GROUP BY efecto
ORDER BY efecto`, esc)
	if err != nil {
		return err
	}
	afectados, err := queryRows(ctx, h.db, `
SELECT book_id, titulo, categoria, efecto,
       precio_base::float8 AS precio_base, precio_escenario::float8 AS precio_escenario,
       indicador_base::float8 AS indicador_base, indicador_escenario::float8 AS indicador_escenario,
       prioridad_base::int AS prioridad_base, prioridad_escenario::int AS prioridad_escenario
FROM v_comparacion_escenarios
WHERE escenario_comparado = $1 AND efecto IN ('entra', 'sale', 'cambia_posicion')
ORDER BY prioridad_escenario NULLS LAST, prioridad_base NULLS LAST`, esc)
	if err != nil {
		return err
	}
	cambios, err := queryRows(ctx, h.db, `
SELECT book_id, titulo, categoria,
       precio_base::float8 AS precio_base, precio_escenario::float8 AS precio_escenario,
       indicador_base::float8 AS indicador_base, indicador_escenario::float8 AS indicador_escenario
FROM v_comparacion_escenarios
WHERE escenario_comparado = $1
  AND (precio_base IS DISTINCT FROM precio_escenario OR indicador_base IS DISTINCT FROM indicador_escenario)
ORDER BY titulo`, esc)
	if err != nil {
		return err
	}
	return c.JSON(fiber.Map{
		"escenario":      esc,
		"kpis":           kpis,
		"resumen":        resumen,
		"afectados":      afectados,
		"cambios_datos":  cambios,
	})
}

// ---------------------------------------------------------------------------------------------
// Simulador de decisiones
// ---------------------------------------------------------------------------------------------

const simSQL = `
WITH o AS (SELECT * FROM fn_decision($1::float8, $2::float8) WHERE escenario = $5::text),
     s AS (SELECT * FROM fn_decision($3::float8, $4::float8) WHERE escenario = $5::text)
SELECT s.book_id, s.titulo, s.categoria, s.precio::float8 AS precio, s.rating_ol::float8 AS rating_ol,
       s.indicador::float8 AS indicador,
       o.cumple_regla AS cumple_original, s.cumple_regla AS cumple_simulado,
       o.prioridad::int AS prioridad_original, s.prioridad::int AS prioridad_simulada,
       CASE WHEN NOT o.cumple_regla AND s.cumple_regla THEN 'entra'
            WHEN o.cumple_regla AND NOT s.cumple_regla THEN 'sale'
            WHEN o.cumple_regla AND s.cumple_regla THEN 'se_mantiene'
            ELSE 'no_cumple' END AS efecto
FROM s JOIN o ON o.book_id = s.book_id
ORDER BY s.cumple_regla DESC, s.prioridad NULLS LAST, o.cumple_regla DESC, s.book_num`

// Simulador recalcula la regla con umbrales distintos a los originales y los compara con los originales
// del escenario elegido. Todo se calcula con parámetros: no se escribe nada en PostgreSQL.
func (h *Handler) Simulador(c *fiber.Ctx) error {
	ctx := c.UserContext()
	reg, err := h.reglaOriginal(ctx)
	if err != nil {
		return err
	}
	esc := c.Query("escenario", "base")
	ok, err := h.escenarioExiste(ctx, esc)
	if err != nil {
		return err
	}
	if !ok {
		return badRequest("escenario %q no existe", esc)
	}
	rating, precio := reg.RatingMin, reg.PrecioMax
	if err := queryFloat(c, "rating_min", &rating); err != nil {
		return err
	}
	if err := queryFloat(c, "precio_max", &precio); err != nil {
		return err
	}
	if err := validarUmbrales(rating, precio); err != nil {
		return err
	}

	filas, err := queryRows(ctx, h.db, simSQL, reg.RatingMin, reg.PrecioMax, rating, precio, esc)
	if err != nil {
		return err
	}
	entran, salen, mantienen := 0, 0, 0
	libros := make([]map[string]any, 0)
	for _, fila := range filas {
		efecto, _ := fila["efecto"].(string)
		switch efecto {
		case "entra":
			entran++
		case "sale":
			salen++
		case "se_mantiene":
			mantienen++
		}
		if efecto != "no_cumple" {
			libros = append(libros, fila)
		}
	}

	fo := Filtros{Escenario: esc, PrecioDesde: 0, PrecioHasta: maxPrecio, RatingMin: reg.RatingMin, PrecioMax: reg.PrecioMax}
	fs := fo
	fs.RatingMin, fs.PrecioMax = rating, precio
	ko, err := h.kpis(ctx, fo)
	if err != nil {
		return err
	}
	ks, err := h.kpis(ctx, fs)
	if err != nil {
		return err
	}
	return c.JSON(fiber.Map{
		"escenario":    esc,
		"original":     fiber.Map{"rating_min": reg.RatingMin, "precio_max": reg.PrecioMax, "kpis": ko},
		"simulado":     fiber.Map{"rating_min": rating, "precio_max": precio, "kpis": ks},
		"entran":       entran,
		"salen":        salen,
		"se_mantienen": mantienen,
		"libros":       libros,
	})
}
