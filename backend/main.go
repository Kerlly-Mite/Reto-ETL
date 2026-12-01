// API del dashboard "Libros para una librería con presupuesto limitado".
// Capa de procesamiento analítico entre el frontend y PostgreSQL.
package main

import (
	"context"
	"errors"
	"log"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/gofiber/fiber/v2/middleware/recover"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/joho/godotenv"
)

func errorHandler(c *fiber.Ctx, err error) error {
	codigo := fiber.StatusInternalServerError
	mensaje := "error interno del servidor"
	var fe *fiber.Error
	if errors.As(err, &fe) {
		codigo = fe.Code
		mensaje = fe.Message
	} else {
		log.Printf("error: %v", err)
	}
	return c.Status(codigo).JSON(fiber.Map{"error": mensaje})
}

func main() {
	// Se leen las credenciales desde el .env de la raíz del repo (o de backend/). Nunca van al frontend.
	_ = godotenv.Load("../.env")
	_ = godotenv.Load(".env")
	cfg := LoadConfig()

	ctx := context.Background()
	pool, err := pgxpool.New(ctx, cfg.DSN())
	if err != nil {
		log.Fatalf("configuración de base de datos inválida: %v", err)
	}
	defer pool.Close()
	if err := pool.Ping(ctx); err != nil {
		log.Fatalf("no se pudo conectar a PostgreSQL en %s:%s (¿está encendido el contenedor y es correcto DB_PASSWORD?): %v",
			cfg.DBHost, cfg.DBPort, err)
	}
	log.Printf("conectado a PostgreSQL %s:%s/%s", cfg.DBHost, cfg.DBPort, cfg.DBName)

	app := fiber.New(fiber.Config{AppName: "BI Libros API", ErrorHandler: errorHandler})
	app.Use(recover.New())
	app.Use(logger.New())
	app.Use(cors.New(cors.Config{
		AllowOrigins: cfg.CORSOrigin,
		AllowMethods: "GET,OPTIONS",
	}))

	h := &Handler{db: pool}
	api := app.Group("/api")
	api.Get("/health", h.Health)
	api.Get("/meta", h.Meta)
	api.Get("/kpis", h.KPIs)
	api.Get("/graficos/top", h.Top)
	api.Get("/graficos/categorias", h.Categorias)
	api.Get("/graficos/dispersion", h.Dispersion)
	api.Get("/libros", h.Libros)
	api.Get("/libros/:book_id", h.Libro)
	api.Get("/escenarios/comparacion", h.Comparacion)
	api.Get("/simulador", h.Simulador)

	log.Fatal(app.Listen(":" + cfg.Port))
}
