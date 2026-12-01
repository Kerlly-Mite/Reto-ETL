# Validación de resultados

Generado por `scripts/validar.py` el 2026-11-30 19:55.

Cada prueba compara lo que muestra el dashboard (API) con una consulta SQL independiente sobre `libros_escenario` (ver `database/validaciones.sql`), usando condiciones equivalentes.

**Resultado: 26 de 26 verificaciones PASS.**

| ID | Condición evaluada | Resultado esperado (SQL) | Resultado observado (dashboard) | Evidencia |
|---|---|---|---|---|
| V1.1 | KPI 1 «libros_evaluables» del escenario base: SQL vs. dashboard | `49` | `49` | PASS |
| V2.1 | KPI 2 «priorizados» del escenario base: SQL vs. dashboard | `12` | `12` | PASS |
| V3.1 | KPI 3 «pct_cumplimiento» del escenario base: SQL vs. dashboard | `24.5` | `24.5` | PASS |
| V4.1 | KPI 4 «valoracion_media» del escenario base: SQL vs. dashboard | `4.24` | `4.24` | PASS |
| V5.1 | KPI 5 «inversion_total» del escenario base: SQL vs. dashboard | `257.73` | `257.73` | PASS |
| V1.2 | KPI 1 «libros_evaluables» del escenario cambio_decision: SQL vs. dashboard | `49` | `49` | PASS |
| V2.2 | KPI 2 «priorizados» del escenario cambio_decision: SQL vs. dashboard | `13` | `13` | PASS |
| V3.2 | KPI 3 «pct_cumplimiento» del escenario cambio_decision: SQL vs. dashboard | `26.5` | `26.5` | PASS |
| V4.2 | KPI 4 «valoracion_media» del escenario cambio_decision: SQL vs. dashboard | `4.24` | `4.24` | PASS |
| V5.2 | KPI 5 «inversion_total» del escenario cambio_decision: SQL vs. dashboard | `291.73` | `291.73` | PASS |
| V1.3 | KPI 1 «libros_evaluables» del escenario duplicado: SQL vs. dashboard | `49` | `49` | PASS |
| V2.3 | KPI 2 «priorizados» del escenario duplicado: SQL vs. dashboard | `12` | `12` | PASS |
| V3.3 | KPI 3 «pct_cumplimiento» del escenario duplicado: SQL vs. dashboard | `24.5` | `24.5` | PASS |
| V4.3 | KPI 4 «valoracion_media» del escenario duplicado: SQL vs. dashboard | `4.24` | `4.24` | PASS |
| V5.3 | KPI 5 «inversion_total» del escenario duplicado: SQL vs. dashboard | `257.73` | `257.73` | PASS |
| V6.1 | Escenario 2: libros que entran (SQL vs. dashboard) | `["And Then There Were None"]` | `["And Then There Were None"]` | PASS |
| V6.2 | Escenario 2: libros que salen | `[]` | `[]` | PASS |
| V7.1 | Escenario 3: filas con valores distintos al base (SQL) | `0` | `0` | PASS |
| V7.2 | Escenario 3: libros afectados según el dashboard | `0` | `0` | PASS |
| V8 (3.8; £40.0) | Simulador: selección simulada e inversión (SQL vs. dashboard) | `[20, 494.27]` | `[20, 494.27]` | PASS |
| V8 (4.5; £35.0) | Simulador: selección simulada e inversión (SQL vs. dashboard) | `[2, 27.33]` | `[2, 27.33]` | PASS |
| V8 (4.0; £20.0) | Simulador: selección simulada e inversión (SQL vs. dashboard) | `[5, 73.59]` | `[5, 73.59]` | PASS |
| V8.4 | Simulador con umbrales originales: entran y salen | `[0, 0]` | `[0, 0]` | PASS |
| V9 | Filtro categoría=Mystery: libros y priorizados (SQL vs. dashboard) | `[32, 7]` | `[32, 7]` | PASS |
| V10 | Selección sin resultados (precio desde £900): la API responde sin error y con 0 libros | `[0, 0]` | `[0, 0]` | PASS |
| V11 | Parámetro inválido (rating_min=9) se rechaza con HTTP 400 | `400` | `400` | PASS |

## Verificaciones manuales (capturas en `screenshots/`)

- Filtros y gráficos: al cambiar escenario, categoría, estado o rango de precio se actualizan KPI, gráficos y tabla.
- Selección sin resultados: precio desde 900 muestra el mensaje «Ningún libro coincide…» con el botón Restablecer.
- Estados de carga y error: apagar el backend muestra el aviso de conexión en lugar de una pantalla en blanco.
