package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"

	"github.com/gofiber/fiber/v2"
)

// maxPrecio es el tope por defecto del filtro de rango de precio (sin restricción).
const maxPrecio = 1000000.0

// Filtros son los parámetros de análisis que llegan por la URL. Ninguno modifica datos en PostgreSQL.
//   - Escenario, Categoria, Estado, PrecioDesde, PrecioHasta: filtros (slice / dice).
//   - RatingMin, PrecioMax: umbrales de la regla (por defecto los originales; el simulador los cambia).
type Filtros struct {
	Escenario   string  `json:"escenario"`
	Categoria   string  `json:"categoria"`
	Estado      string  `json:"estado"`
	PrecioDesde float64 `json:"precio_desde"`
	PrecioHasta float64 `json:"precio_hasta"`
	RatingMin   float64 `json:"rating_min"`
	PrecioMax   float64 `json:"precio_max"`
}

var estadosValidos = map[string]bool{
	"": true, "evaluable": true, "sin_valoracion": true, "sin_coincidencia": true,
}

func badRequest(formato string, a ...any) error {
	return fiber.NewError(fiber.StatusBadRequest, fmt.Sprintf(formato, a...))
}

// queryFloat lee un parámetro numérico opcional de la URL; si no viene, deja el valor como está.
func queryFloat(c *fiber.Ctx, nombre string, destino *float64) error {
	v := strings.TrimSpace(c.Query(nombre))
	if v == "" {
		return nil
	}
	x, err := strconv.ParseFloat(v, 64)
	if err != nil || math.IsNaN(x) || math.IsInf(x, 0) {
		return badRequest("el parámetro %q no es un número válido", nombre)
	}
	*destino = x
	return nil
}

func validarUmbrales(rating, precio float64) error {
	if rating < 0 || rating > 5 {
		return badRequest("rating_min debe estar entre 0 y 5")
	}
	if precio < 0 || precio > maxPrecio {
		return badRequest("precio_max debe ser un valor positivo")
	}
	return nil
}

// parseFiltros lee y valida los filtros de la petición.
func (h *Handler) parseFiltros(c *fiber.Ctx) (Filtros, error) {
	ctx := c.UserContext()
	reg, err := h.reglaOriginal(ctx)
	if err != nil {
		return Filtros{}, err
	}
	f := Filtros{
		Escenario:   c.Query("escenario", "base"),
		Categoria:   strings.TrimSpace(c.Query("categoria")),
		Estado:      strings.TrimSpace(c.Query("estado")),
		PrecioDesde: 0,
		PrecioHasta: maxPrecio,
		RatingMin:   reg.RatingMin,
		PrecioMax:   reg.PrecioMax,
	}
	for nombre, destino := range map[string]*float64{
		"precio_desde": &f.PrecioDesde,
		"precio_hasta": &f.PrecioHasta,
		"rating_min":   &f.RatingMin,
		"precio_max":   &f.PrecioMax,
	} {
		if err := queryFloat(c, nombre, destino); err != nil {
			return Filtros{}, err
		}
	}

	ok, err := h.escenarioExiste(ctx, f.Escenario)
	if err != nil {
		return Filtros{}, err
	}
	if !ok {
		return Filtros{}, badRequest("escenario %q no existe", f.Escenario)
	}
	if !estadosValidos[f.Estado] {
		return Filtros{}, badRequest("estado %q no es válido", f.Estado)
	}
	if f.PrecioDesde > f.PrecioHasta {
		return Filtros{}, badRequest("precio_desde no puede ser mayor que precio_hasta")
	}
	if err := validarUmbrales(f.RatingMin, f.PrecioMax); err != nil {
		return Filtros{}, err
	}
	return f, nil
}

// args devuelve los parámetros posicionales $1..$7 de coreCTE (más los extra, si hay).
func (f Filtros) args(extra ...any) []any {
	base := []any{f.RatingMin, f.PrecioMax, f.Escenario, f.Categoria, f.Estado, f.PrecioDesde, f.PrecioHasta}
	return append(base, extra...)
}

// coreCTE es el corazón analítico: aplica la regla de decisión con los umbrales dados (fn_decision)
// y luego los filtros. La prioridad se calcula antes de filtrar, así el orden no cambia al filtrar.
const coreCTE = `
WITH d AS (
    SELECT * FROM fn_decision($1::float8, $2::float8)
    WHERE escenario = $3::text
      AND ($4::text = '' OR categoria = $4::text)
      AND ($5::text = '' OR estado = $5::text)
      AND precio BETWEEN $6::float8 AND $7::float8
)
`
