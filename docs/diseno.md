# Diseño del dashboard · "Libros para una librería con presupuesto limitado"

> Reto BI: del ETL al dashboard decisional · Inteligencia de Negocios (UPSE)
> Estudiante: Kerlly Belinda Mite Chalén

## 1. Definición previa

| Elemento | Definición |
|---|---|
| **Audiencia** | Responsable de compras (adquisiciones) de una librería pequeña. No necesita saber SQL ni Python. |
| **Decisión** | Qué libros de las categorías *Mystery*, *Classics* y *Travel* conviene comprar primero y en qué orden, sin superar el precio máximo y exigiendo una valoración mínima de los lectores. |
| **Alcance** | **Táctico**: se decide qué comprar en el próximo ciclo de compra, no la estrategia de la librería. |
| **Frecuencia** | Se consulta antes de cada ciclo de compra (por ejemplo, cada mes) y cada vez que cambian los precios del proveedor o se quiere probar otros umbrales. |

**Regla de decisión (del Reto ETL):** un libro se prioriza si `rating_ol >= 4.0` **y** `precio <= £35`.
Los priorizados se ordenan por el indicador `rating_ol / precio * 10` (puntos de valoración por cada £10).

## 2. Preguntas de negocio

1. **¿Qué libros conviene comprar primero y cuánto costaría esa compra?** (KPI de priorizados, inversión estimada y gráfico de barras ordenadas por indicador.)
2. **¿Qué categorías concentran los libros priorizados y cuáles se quedan sin opciones?** (Barras apiladas por categoría: priorizados vs. no priorizados.)
3. **¿Cómo se relacionan precio y valoración, y qué pasaría si se cambian los umbrales?** (Dispersión con líneas de umbral y simulador.)
4. **¿La decisión se mantiene si cambian o se repiten datos de entrada?** (Comparación de los 3 escenarios.)

> Principio de diseño: ningún componente se incluye si no responde una de estas preguntas.

## 3. Wireframe inicial

```
+--------------------------------------------------------------------------------+
| Libros para una librería con presupuesto limitado    Escenario activo: Base    |
| Última actualización de datos: ...                   Filtros activos: ...      |
+--------------------------------------------------------------------------------+
| [Escenario v] [Categoría v] [Estado v] [Rango de precio]      [Restablecer]    |
+--------------------------------------------------------------------------------+
| KPI 1          | KPI 2         | KPI 3          | KPI 4         | KPI 5         |
| Evaluables     | Priorizados   | % cumplimiento | Valoración    | Inversión £   |
+--------------------------------------+-----------------------------------------+
| P1 · Top libros priorizados          | P3 · Precio vs. valoración (dispersión) |
|     (barras ordenadas por indicador) |     con líneas de umbral                |
+--------------------------------------+-----------------------------------------+
| P2 · Composición por categoría       | P4 · Comparación de escenarios          |
|     (barras apiladas)                |     (base / cambio / conservación)      |
+--------------------------------------+-----------------------------------------+
| SIMULADOR: [Escenario] [Valoración mín ----o---] [Precio máx ----o---] [Reset]  |
|   Selección original: N      Selección simulada: M      Entran: x   Salen: y   |
+--------------------------------------------------------------------------------+
| Tabla de detalle: título · categoría · precio · valoración · votos · indicador  |
|                   · prioridad · cumple regla (clic en una fila = ficha del libro)|
+--------------------------------------------------------------------------------+
| Hallazgos analíticos y acción recomendada                                       |
+--------------------------------------------------------------------------------+
```

(En la entrega final se agrega `wireframe.png` con este mismo diseño.)

## 4. Prueba de los cinco segundos

- **¿Qué situación está ocurriendo?** Cuántos libros cumplen la regla de compra (KPI de priorizados y % de cumplimiento).
- **¿Qué requiere atención?** Los libros priorizados y los que quedan fuera por muy poco (cerca de los umbrales).
- **¿Dónde continuar?** Filtros, simulador y clic en un libro para ver su detalle.

## 5. Selección de visualizaciones

| Gráfico | Pregunta que responde | Por qué este tipo |
|---|---|---|
| Barras ordenadas (Top por indicador) | P1: ¿qué comprar primero? | Compara entidades (libros) ordenadas por un mismo indicador. |
| Barras apiladas por categoría | P2: ¿qué categorías concentran la selección? | Muestra composición: priorizados y no priorizados dentro de cada categoría. |
| Dispersión precio vs. valoración | P3: ¿cómo se relacionan las dos variables de la regla? | Relaciona dos variables numéricas; las líneas de umbral muestran la región que cumple la regla. |
| Barras de comparación de escenarios | P4: ¿cambia la decisión? | Compara cada escenario contra el base, con las entidades que entran, salen o cambian. |

**No se usan líneas temporales:** los datos no tienen una dimensión temporal válida. Los tres escenarios son variantes independientes de los datos, no periodos, y por eso no se suman entre sí.

## 6. Conexión con operaciones OLAP

| Operación | Interacción en el dashboard |
|---|---|
| **Slice** | Fijar un escenario (o una categoría) y ver solo ese corte. |
| **Dice** | Combinar varios filtros a la vez: escenario + categoría + estado + rango de precio. |
| **Drill-down** | Pasar del total a una categoría y de la categoría a la ficha de un libro. |
| **Roll-up** | Volver del libro a la categoría y de la categoría al total (botón Restablecer). |

## 7. Arquitectura y justificación del stack

```
React + Vite + Tailwind + Recharts   (presentación: KPI, gráficos, filtros, simulador, tabla)
              ↕  API REST (JSON)
Go + Fiber                           (procesamiento analítico: consultas, agregaciones, regla)
              ↕  pool de conexiones (credenciales solo en el servidor)
PostgreSQL 16 (Docker Compose)       (libros_escenario, función fn_decision y vistas v_*)
```

| Criterio | Justificación |
|---|---|
| **Conectividad** | Go/Fiber se conecta a PostgreSQL con un pool de conexiones; el frontend solo habla con la API, así que las credenciales nunca llegan al navegador. |
| **Facilidad de desarrollo** | Ya se usó este stack (Go/Fiber + React + Docker + PostgreSQL) en un proyecto anterior de la carrera. |
| **Personalización** | React y Recharts permiten construir filtros, simulador y gráficos a medida, sin plataformas de dashboards. |
| **Mantenibilidad** | Tres capas separadas; la lógica de decisión vive en una función SQL (`fn_decision`) y se reutiliza para KPI, comparación y simulador. |
| **Despliegue** | Docker Compose levanta la base con un solo comando y carga los datos automáticamente. |

## 8. Granularidad de los datos

`libros_escenario`: **1 fila por libro y escenario** (clave `escenario + book_id`). 62 libros por escenario × 3 escenarios = 186 filas.
Los libros sin valoración (`sin_valoracion` o `sin_coincidencia`) no se pueden evaluar y nunca cumplen la regla.
