"""
Valida que lo que muestra el dashboard (API) coincide con SQL independiente sobre PostgreSQL.

Uso (con la base y el backend encendidos, desde la raíz del repo):
    pip install psycopg2-binary python-dotenv
    python scripts/validar.py

Genera docs/validaciones.md con: condición evaluada, resultado esperado, resultado observado y evidencia (PASS/FAIL).
"""
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime

import psycopg2
from dotenv import load_dotenv

load_dotenv()
API = os.getenv("VALIDAR_API_URL", f"http://localhost:{os.getenv('API_PORT', '8081')}")
RATING, PRECIO = 4.0, 35.0  # regla original del ETL


def conectar():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"), port=os.getenv("DB_PORT", "5434"),
        dbname=os.getenv("DB_NAME", "reto_etl"), user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD", ""))


def api(ruta, **params):
    qs = urllib.parse.urlencode({k: v for k, v in params.items() if v not in (None, "")})
    url = f"{API}/api{ruta}" + (f"?{qs}" if qs else "")
    with urllib.request.urlopen(url, timeout=15) as r:
        return json.load(r)


def sql_kpis(cur, esc, rating=RATING, precio=PRECIO, categoria=None):
    # SQL independiente: solo la tabla libros_escenario, sin vistas ni fn_decision.
    args = [rating, precio] * 4 + [esc]
    extra = ""
    if categoria:
        extra = " AND categoria = %s"
        args.append(categoria)
    cur.execute(f"""
        SELECT COUNT(*),
               COUNT(*) FILTER (WHERE estado = 'evaluable'),
               COUNT(*) FILTER (WHERE rating_ol >= %s AND precio <= %s),
               COALESCE(ROUND((AVG(rating_ol) FILTER (WHERE rating_ol >= %s AND precio <= %s))::numeric, 2), 0),
               COALESCE(ROUND((SUM(precio) FILTER (WHERE rating_ol >= %s AND precio <= %s))::numeric, 2), 0),
               COALESCE(ROUND((100.0 * COUNT(*) FILTER (WHERE rating_ol >= %s AND precio <= %s)
                      / NULLIF(COUNT(*) FILTER (WHERE estado = 'evaluable'), 0))::numeric, 1), 0)
        FROM libros_escenario WHERE escenario = %s{extra}""", args)
    t, ev, pri, val, inv, pct = cur.fetchone()
    return dict(libros_totales=t, libros_evaluables=ev, priorizados=pri,
                valoracion_media=float(val), inversion_total=float(inv), pct_cumplimiento=float(pct))


resultados = []


def registrar(id_, condicion, esperado, observado):
    ok = esperado == observado
    resultados.append((id_, condicion, esperado, observado, "PASS" if ok else "FAIL"))
    print(f"[{'PASS' if ok else 'FAIL'}] {id_}: {condicion}\n        esperado={esperado}\n        observado={observado}")


def main():
    conn = conectar()
    cur = conn.cursor()
    try:
        api("/health")
    except (urllib.error.URLError, OSError) as e:
        sys.exit(f"No se pudo llamar a la API en {API}: {e}\n¿Está corriendo 'go run .' en backend/?")

    # V1-V5: cinco KPI por escenario
    nombres = ["libros_evaluables", "priorizados", "pct_cumplimiento", "valoracion_media", "inversion_total"]
    for i, esc in enumerate(["base", "cambio_decision", "duplicado"], start=1):
        esp = sql_kpis(cur, esc)
        obs = api("/kpis", escenario=esc)["kpis"]
        for j, n in enumerate(nombres, start=1):
            registrar(f"V{j}.{i}", f"KPI {j} «{n}» del escenario {esc}: SQL vs. dashboard", esp[n], round(obs[n], 2))

    # V6: escenario 2 — libros que entran / salen
    cur.execute("""SELECT c.titulo FROM libros_escenario c
                   JOIN libros_escenario b ON b.book_id = c.book_id AND b.escenario = 'base'
                   WHERE c.escenario = 'cambio_decision' AND c.rating_ol >= %s AND c.precio <= %s
                     AND NOT (b.rating_ol >= %s AND b.precio <= %s)""", (RATING, PRECIO, RATING, PRECIO))
    entran_sql = sorted(r[0] for r in cur.fetchall())
    comp = api("/escenarios/comparacion", escenario="cambio_decision")
    entran_api = sorted(a["titulo"] for a in comp["afectados"] if a["efecto"] == "entra")
    salen_api = [a["titulo"] for a in comp["afectados"] if a["efecto"] == "sale"]
    registrar("V6.1", "Escenario 2: libros que entran (SQL vs. dashboard)", entran_sql, entran_api)
    registrar("V6.2", "Escenario 2: libros que salen", [], salen_api)

    # V7: escenario 3 — la duplicación no altera la decisión
    comp3 = api("/escenarios/comparacion", escenario="duplicado")
    cur.execute("""SELECT COUNT(*) FROM libros_escenario d JOIN libros_escenario b
                   ON b.book_id = d.book_id AND b.escenario = 'base'
                   WHERE d.escenario = 'duplicado'
                     AND (d.precio IS DISTINCT FROM b.precio OR d.rating_ol IS DISTINCT FROM b.rating_ol)""")
    registrar("V7.1", "Escenario 3: filas con valores distintos al base (SQL)", 0, cur.fetchone()[0])
    registrar("V7.2", "Escenario 3: libros afectados según el dashboard", 0, len(comp3["afectados"]))

    # V8: simulador con otros umbrales
    for (r, p) in [(3.8, 40.0), (4.5, 35.0), (4.0, 20.0)]:
        esp = sql_kpis(cur, "base", r, p)
        obs = api("/simulador", escenario="base", rating_min=r, precio_max=p)
        registrar(f"V8 ({r}; £{p})", "Simulador: selección simulada e inversión (SQL vs. dashboard)",
                  [esp["priorizados"], esp["inversion_total"]],
                  [obs["simulado"]["kpis"]["priorizados"], round(obs["simulado"]["kpis"]["inversion_total"], 2)])
    obs = api("/simulador", escenario="base")
    registrar("V8.4", "Simulador con umbrales originales: entran y salen", [0, 0], [obs["entran"], obs["salen"]])

    # V9: filtro por categoría
    esp = sql_kpis(cur, "base", categoria="Mystery")
    obs = api("/kpis", escenario="base", categoria="Mystery")["kpis"]
    registrar("V9", "Filtro categoría=Mystery: libros y priorizados (SQL vs. dashboard)",
              [esp["libros_totales"], esp["priorizados"]], [obs["libros_totales"], obs["priorizados"]])

    # V10: selección sin resultados
    lista = api("/libros", escenario="base", precio_desde=900)
    kp = api("/kpis", escenario="base", precio_desde=900)["kpis"]
    registrar("V10", "Selección sin resultados (precio desde £900): la API responde sin error y con 0 libros",
              [0, 0], [lista["total"], kp["libros_totales"]])

    # V11: parámetro inválido
    try:
        api("/simulador", rating_min=9)
        codigo = 200
    except urllib.error.HTTPError as e:
        codigo = e.code
    registrar("V11", "Parámetro inválido (rating_min=9) se rechaza con HTTP 400", 400, codigo)

    total, ok = len(resultados), sum(1 for r in resultados if r[4] == "PASS")
    with open("docs/validaciones.md", "w", encoding="utf-8") as f:
        f.write("# Validación de resultados\n\n")
        f.write(f"Generado por `scripts/validar.py` el {datetime.now():%Y-%m-%d %H:%M}.\n\n")
        f.write("Cada prueba compara lo que muestra el dashboard (API) con una consulta SQL independiente "
                "sobre `libros_escenario` (ver `database/validaciones.sql`), usando condiciones equivalentes.\n\n")
        f.write(f"**Resultado: {ok} de {total} verificaciones PASS.**\n\n")
        f.write("| ID | Condición evaluada | Resultado esperado (SQL) | Resultado observado (dashboard) | Evidencia |\n|---|---|---|---|---|\n")
        for id_, cond, esp, obs, est in resultados:
            f.write(f"| {id_} | {cond} | `{json.dumps(esp, ensure_ascii=False)}` | `{json.dumps(obs, ensure_ascii=False)}` | {est} |\n")
        f.write("\n## Verificaciones manuales (capturas en `screenshots/`)\n\n"
                "- Filtros y gráficos: al cambiar escenario, categoría, estado o rango de precio se actualizan KPI, gráficos y tabla.\n"
                "- Selección sin resultados: precio desde 900 muestra el mensaje «Ningún libro coincide…» con el botón Restablecer.\n"
                "- Estados de carga y error: apagar el backend muestra el aviso de conexión en lugar de una pantalla en blanco.\n")
    print(f"\n{ok}/{total} verificaciones PASS · informe: docs/validaciones.md")
    sys.exit(0 if ok == total else 1)


if __name__ == "__main__":
    main()
