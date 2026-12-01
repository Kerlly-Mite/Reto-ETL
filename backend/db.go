package main

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
)

// Handler guarda el pool de conexiones a PostgreSQL que usan todos los endpoints.
type Handler struct {
	db *pgxpool.Pool
}

// Regla son los umbrales originales definidos en el ETL (tabla regla_original).
type Regla struct {
	RatingMin float64 `json:"rating_min"`
	PrecioMax float64 `json:"precio_max"`
}

func (h *Handler) reglaOriginal(ctx context.Context) (Regla, error) {
	var r Regla
	err := h.db.QueryRow(ctx,
		"SELECT rating_min, precio_max FROM regla_original WHERE id = 1").Scan(&r.RatingMin, &r.PrecioMax)
	return r, err
}

func (h *Handler) escenarioExiste(ctx context.Context, escenario string) (bool, error) {
	var ok bool
	err := h.db.QueryRow(ctx,
		"SELECT EXISTS (SELECT 1 FROM escenario_info WHERE escenario = $1)", escenario).Scan(&ok)
	return ok, err
}

// queryRows ejecuta una consulta parametrizada y devuelve las filas como lista de mapas
// (columna -> valor), listas para serializar a JSON. Nunca concatena texto del usuario en el SQL.
func queryRows(ctx context.Context, db *pgxpool.Pool, sql string, args ...any) ([]map[string]any, error) {
	rows, err := db.Query(ctx, sql, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	campos := rows.FieldDescriptions()
	salida := make([]map[string]any, 0)
	for rows.Next() {
		valores, err := rows.Values()
		if err != nil {
			return nil, err
		}
		fila := make(map[string]any, len(campos))
		for i, campo := range campos {
			fila[campo.Name] = valores[i]
		}
		salida = append(salida, fila)
	}
	return salida, rows.Err()
}
