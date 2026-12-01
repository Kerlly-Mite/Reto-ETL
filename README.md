# Libros para una librería con presupuesto limitado

**Reto BI: del ETL al dashboard decisional** · Inteligencia de Negocios · UPSE
Estudiante: Kerlly Belinda Mite Chalén

Aplicación web de inteligencia de negocios que convierte los datos del *Reto ETL: dos fuentes, una decisión* en un dashboard interactivo para decidir **qué libros comprar primero** cuando el presupuesto es limitado.

🎥 **Video de demostración:** PEGAR_AQUÍ_EL_ENLACE_DEL_VIDEO

![Dashboard](screenshots/01_dashboard.png)
| ![Filtros](screenshots/02_filtros.png) | ![Comparación](screenshots/03_comparacion.png) |
| ![Simulador](screenshots/04_simulador.png) | ![Ficha](screenshots/05_ficha_libro.png) |
| ![Detalle](screenshots/06_tabla_detalle.png) | ![Sin resultados](screenshots/07_sin_resultados.png) |

## Problema, audiencia y objetivo de negocio

| | |
|---|---|
| **Problema** | Una librería pequeña debe elegir qué libros comprar (*Mystery*, *Classics*, *Travel*) con un precio máximo por libro y exigiendo una valoración mínima de los lectores. |
| **Audiencia** | Responsable de compras. No necesita SQL ni código. |
| **Decisión** | Qué libros comprar primero y en qué orden. Alcance táctico, consulta antes de cada ciclo de compra. |
| **Regla (ETL)** | `valoración ≥ 4.0` y `precio ≤ £35`; orden por indicador `valoración / precio × 10`. |

## Tecnologías
React + Vite + Tailwind CSS + Recharts · Go + Fiber + pgx · PostgreSQL 16 · Docker Compose · (ETL: Python, requests, BeautifulSoup, pandas).
Justificación del stack en [`docs/diseno.md`](docs/diseno.md).

## Arquitectura

```
React (frontend/)  ↔  API REST Go + Fiber (backend/)  ↔  PostgreSQL (libros_escenario, fn_decision, vistas v_*)
 KPI, gráficos,        consultas parametrizadas,            datos del ETL, 3 escenarios
 filtros, simulador    reglas de decisión, solo lectura
```

## Instalación y ejecución

Requisitos: Docker, Go 1.22+, Node 18+ y Python 3.10+ (solo para validar).

```bash
# 1) Configuración
cp .env.example .env            # en Windows: copy .env.example .env  (y complete DB_PASSWORD)

# 2) Base de datos (crea la BD y carga datos.sql y vistas.sql automáticamente)
docker compose up -d db

# 3) API
cd backend
go mod tidy
go run .                        # http://localhost:8081/api/health

# 4) Frontend (otra terminal)
cd frontend
npm install
npm run dev                     # http://localhost:5190
```

### Inicializar / reiniciar la base de datos
Los scripts de `database/` se cargan solo la primera vez que se crea el volumen. Para empezar de cero:
```bash
docker compose down -v && docker compose up -d db
```
- `database/datos.sql`: tabla `libros_escenario` (resultado del ETL: 62 libros × 3 escenarios).
- `database/vistas.sql`: regla original, función `fn_decision`, vistas de KPI y comparación.
- `database/validaciones.sql`: consultas SQL independientes para validar.

### Validación automática
Con la base y la API encendidas: `python scripts/validar.py` genera [`docs/validaciones.md`](docs/validaciones.md).

## Funcionalidades
- **Conexión real a PostgreSQL** desde el servidor, sin credenciales en el frontend y sin datos escritos a mano.
- **5 KPI** con diccionario ([`docs/indicadores.md`](docs/indicadores.md)): libros evaluables, priorizados, % de cumplimiento, valoración media e inversión estimada (+ variación vs. base).
- **4 gráficos** que responden preguntas distintas: barras ordenadas, barras apiladas por categoría, dispersión precio vs. valoración y comparación de escenarios. No hay líneas temporales porque los datos no tienen dimensión temporal.
- **Interactividad (OLAP):** selector de escenario y filtros de categoría, estado y precio (*slice*/*dice*); clic en categoría o libro (*drill-down*); Restablecer (*roll-up*).
- **Comparación de escenarios:** entran, salen, cambian de posición y los datos de entrada que lo explican. Los escenarios son variantes independientes, no periodos.
- **Simulador:** umbrales independientes de valoración y precio; compara contra los originales y no modifica la base.
- **Estados de carga, error y sin resultados**, escenario y filtros activos visibles, última actualización de datos y diseño responsive.

## Documentación
- [Diseño, preguntas de negocio, wireframe y stack](docs/diseno.md) · [Wireframe](docs/wireframe.png)
- [Diccionario de KPI y de datos](docs/indicadores.md)
- [Validaciones](docs/validaciones.md)
- [Hallazgos y recomendaciones](docs/hallazgos.md)
- [API (backend)](backend/README.md) · [Guion del video](docs/guion_video.md)
- ETL original: `reto_etl.ipynb`, `crear_bd.py` y `data/`

## Estructura del repositorio
```
├── backend/        API Go + Fiber
├── frontend/       React + Vite + Tailwind + Recharts
├── database/       datos.sql · vistas.sql · validaciones.sql
├── docs/           diseno.md · wireframe.png · indicadores.md · validaciones.md · hallazgos.md
├── scripts/        validar.py
├── screenshots/    capturas del dashboard
├── data/ · reto_etl.ipynb · crear_bd.py   (ETL de la actividad anterior)
├── docker-compose.yml · .env.example · .gitignore
```
