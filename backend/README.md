# Backend · API del dashboard (Go + Fiber + PostgreSQL)

Capa de procesamiento analítico. Se conecta a PostgreSQL desde el servidor (las credenciales viven en `.env`,
nunca en el frontend) y expone los datos ya calculados en JSON. Todas las consultas son parametrizadas
y de solo lectura: **ni los filtros ni el simulador modifican datos**.

## Ejecutar

```bash
# 1) Base de datos (desde la raíz del repo)
docker compose up -d db

# 2) API (desde backend/)
cd backend
go mod tidy        # solo la primera vez: descarga dependencias y crea go.sum
go run .
```

Lee `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` y `DB_PASSWORD` del `.env` de la raíz. Puerto de la API: `API_PORT` (8080).

## Endpoints

| Endpoint | Para qué sirve |
|---|---|
| `GET /api/health` | Comprueba la conexión con PostgreSQL. |
| `GET /api/meta` | Escenarios, regla original, categorías, rango de precios y última actualización. |
| `GET /api/kpis` | KPI del escenario y filtros activos (+ variación vs. base). |
| `GET /api/graficos/top?limit=10` | Barras ordenadas: libros priorizados por indicador. |
| `GET /api/graficos/categorias` | Barras apiladas: composición por categoría. |
| `GET /api/graficos/dispersion` | Dispersión precio vs. valoración. |
| `GET /api/libros` | Tabla de detalle (prioridad y clasificación). |
| `GET /api/libros/:book_id` | Ficha de un libro en los 3 escenarios (drill-down). |
| `GET /api/escenarios/comparacion?escenario=cambio_decision` | Entran, salen, cambian de posición y datos que lo explican. |
| `GET /api/simulador?escenario=base&rating_min=3.8&precio_max=40` | Original vs. simulado con otros umbrales. |

**Parámetros comunes de filtro:** `escenario` (base | cambio_decision | duplicado), `categoria`, `estado`
(evaluable | sin_valoracion | sin_coincidencia), `precio_desde`, `precio_hasta`.
**Umbrales:** `rating_min` y `precio_max` (por defecto, los originales de `regla_original`).

## Archivos

| Archivo | Contenido |
|---|---|
| `main.go` | Arranque, conexión, CORS y rutas. |
| `config.go` | Variables de entorno y cadena de conexión. |
| `db.go` | Pool, consultas genéricas y regla original. |
| `filtros.go` | Lectura/validación de parámetros y CTE analítico común. |
| `handlers.go` | Un manejador por endpoint. |
