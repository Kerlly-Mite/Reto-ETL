# Diccionario de KPI y de datos

Todos los KPI se calculan desde la vista `v_kpi_escenario` (umbrales originales: valoración ≥ 4.0 y precio ≤ £35).
Granularidad base: 1 fila por libro y escenario. Los KPI se recalculan según el escenario y los filtros activos.

## Diccionario de KPI

| # | KPI | Significado | Fórmula | Unidad | Referencia | Dirección esperada |
|---|---|---|---|---|---|---|
| 1 | **Libros evaluables** | Libros con valoración de lectores disponible (se pueden comparar contra la regla). | `COUNT(*) WHERE estado = 'evaluable'` | libros | Total de libros del escenario | Mayor es mejor (más evidencia) |
| 2 | **Libros priorizados** | Libros que cumplen la regla de compra. | `COUNT(*) WHERE rating_ol >= 4.0 AND precio <= 35` | libros | Escenario base | Según el presupuesto de compra |
| 3 | **% de cumplimiento** | Proporción de evaluables que cumple la regla. | `priorizados / evaluables * 100` | % | Escenario base | Mayor indica más opciones de compra |
| 4 | **Valoración media de priorizados** | Calidad promedio percibida de lo que se compraría. | `AVG(rating_ol) WHERE cumple_regla` | puntos (1 a 5) | Umbral mínimo 4.0 | Mayor es mejor |
| 5 | **Inversión estimada** | Costo de comprar una unidad de cada libro priorizado. | `SUM(precio) WHERE cumple_regla` | £ | Presupuesto de la librería | Menor, a igual calidad |
| 6 | **Variación vs. base** *(complementario)* | Diferencia de priorizados frente al escenario base. | `priorizados_escenario - priorizados_base` | libros | Base = 0 | Informativo |

**Filtros aplicables:** escenario, categoría, estado y rango de precio. En el simulador, además, los dos umbrales.

### Interpretación, responsable y acción

| KPI | Interpretación | Responsable | Acción que orienta |
|---|---|---|---|
| Evaluables | Si es bajo, hay muchos libros sin evidencia de lectores. | Responsable de compras | Buscar otra fuente de valoraciones para los no evaluables. |
| Priorizados | Tamaño de la lista de compra. | Responsable de compras | Armar el pedido con los primeros de la lista. |
| % cumplimiento | Qué tan exigente es la regla. | Responsable de compras / gerencia | Ajustar umbrales si la lista es muy corta o muy larga. |
| Valoración media | Calidad esperada de la compra. | Responsable de compras | Verificar que la compra no sacrifique calidad por precio. |
| Inversión estimada | Dinero necesario para comprar la lista. | Gerencia / finanzas | Comparar contra el presupuesto disponible. |
| Variación vs. base | Sensibilidad de la decisión ante cambios en los datos. | Responsable de compras | Revisar precios que cambien la lista. |

## Valores esperados (escenarios del ETL, umbrales originales)

Servirán como referencia para la validación con SQL independiente.

| Escenario | Libros | Evaluables | Priorizados | % cumplimiento | Valoración media | Inversión (£) | Variación vs. base |
|---|---|---|---|---|---|---|---|
| base | 62 | 49 | 12 | 24.5 | 4.24 | 257.73 | 0 |
| cambio_decision | 62 | 49 | 13 | 26.5 | 4.24 | 291.73 | +1 |
| duplicado | 62 | 49 | 12 | 24.5 | 4.24 | 257.73 | 0 |

## Diccionario de datos

| Objeto | Tipo | Descripción |
|---|---|---|
| `libros_escenario` | Tabla (del ETL) | 1 fila por libro y escenario: título, categoría, precio (£), estrellas de la tienda, votos y valoración de Open Library, indicador y estado. |
| `regla_original` | Tabla | Umbrales originales del ETL: `rating_min = 4.0`, `precio_max = 35.0`. |
| `escenario_info` | Tabla | Nombre y descripción de los 3 escenarios. |
| `datos_metadata` | Tabla | Metadatos, incluida la fecha de última carga de datos. |
| `fn_decision(rating, precio)` | Función | Aplica la regla con cualquier par de umbrales sin modificar los datos. Es la base del simulador. |
| `v_decision_original` | Vista | `fn_decision` con los umbrales originales: cumple/no cumple y prioridad. |
| `v_kpi_escenario` | Vista | KPI por escenario. |
| `v_comparacion_escenarios` | Vista | Efecto (entra, sale, cambia posición, sin cambio) de cada escenario contra el base. |
