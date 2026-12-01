# Hallazgos analíticos y acción recomendada

Todos los valores se obtienen explorando el dashboard con el **escenario Base** y **sin filtros adicionales**
(regla original: valoración ≥ 4.0 y precio ≤ £35). Se pueden reproducir en la pantalla principal.

## Hallazgo 1 · La regla deja pocas opciones y se concentra en una categoría

- **Situación observada:** solo 12 de los 49 libros evaluables cumplen la regla (24.5 %). *Mystery* concentra 7 de esos 12; *Classics* aporta 4 y *Travel* apenas 1.
- **Indicador o visualización:** KPI «% de cumplimiento» y gráfico de barras apiladas por categoría.
- **Valores:** *Mystery* 7 de 24 evaluables (29.2 %), *Classics* 4 de 17 (23.5 %), *Travel* 1 de 8 (12.5 %). Inversión estimada de la lista: £257.73.
- **Escenario y filtros:** Base, sin filtros.
- **Limitaciones:** 13 libros (8 *Mystery*, 3 *Travel*, 2 *Classics*) no tienen valoración y no se pueden evaluar; la composición de la muestra (32 *Mystery*, 19 *Classics*, 11 *Travel*) influye en estos porcentajes.

## Hallazgo 2 · Varias valoraciones altas se apoyan en muy pocos votos

- **Situación observada:** 5 de los 12 libros priorizados tienen 5 votos o menos en Open Library, y 3 tienen 2 votos o menos. Los dos primeros de la lista por valoración (5.0) son de ese grupo.
- **Indicador o visualización:** tabla de detalle (columna Votos) y barras ordenadas por indicador.
- **Valores:** *Tastes Like Fear* (valoración 5.0, 2 votos, indicador 4.68) encabeza la lista; solo 5 de los 12 priorizados superan los 50 votos.
- **Escenario y filtros:** Base, sin filtros.
- **Limitaciones:** el ETL no define un mínimo de votos; con pocos votos, la valoración puede cambiar mucho al agregarse una opinión más. Este análisis es descriptivo y no explica por qué los votos son pocos.

## Hallazgo 3 · Tres libros bien valorados quedan fuera por precio, uno por solo un centavo

- **Situación observada:** con la regla original, 3 libros con valoración ≥ 4.0 no se priorizan porque cuestan entre £35.01 y £37.46.
- **Indicador o visualización:** gráfico de dispersión precio vs. valoración (puntos grises justo a la derecha de la línea de precio) y comparación de escenarios.
- **Valores:** *And Then There Were None* (£35.01, valoración 4.22), *Sense and Sensibility* (£37.46, 4.02) y *Under the Tuscan Sun* (£37.33, 4.00). En el Escenario 2, con *And Then There Were None* a £34.00, la selección pasa de 12 a 13 libros y la inversión de £257.73 a £291.73.
- **Escenario y filtros:** Base y «Cambio que altera la decisión».
- **Limitaciones:** el precio se tomó de una sola fuente (books.toscrape.com) y la variación del Escenario 2 es una modificación de prueba, no un cambio real de precio del proveedor.

## Acción recomendada

**Qué se propone:** armar el primer pedido con los libros priorizados que tengan más respaldo (los 7 con más de 5 votos), dejar los 5 restantes como segunda tanda hasta confirmar su valoración en otra fuente, y consultar al proveedor si puede ofrecer un precio de £35 o menos para *And Then There Were None* y los otros dos libros cercanos al umbral.

**Quién podría ejecutarla:** el responsable de compras de la librería, con apoyo de gerencia para aprobar la inversión (£257.73 por una unidad de cada libro priorizado).

**Evidencia que la sustenta:** KPI de priorizados e inversión (Hallazgo 1), columna Votos de la tabla de detalle (Hallazgo 2) y comparación del Escenario 2 (Hallazgo 3). Usar el simulador para ver qué pasa con otros umbrales (por ejemplo, 3.8 y £40 selecciona 20 libros por £494.27).

**Advertencia:** estas relaciones son descriptivas; no se afirma que el precio cause la valoración ni que la valoración garantice ventas.
