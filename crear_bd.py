from pathlib import Path
from getpass import getpass
from dotenv import dotenv_values
import psycopg2
from psycopg2 import sql

ENV = Path(".env")

if not ENV.exists():
    print("No existe .env. Escriba los datos de su PostgreSQL (Enter = valor entre corchetes).")
    host = input("Servidor [localhost]: ").strip() or "localhost"
    port = input("Puerto [5432]: ").strip() or "5432"
    user = input("Usuario [postgres]: ").strip() or "postgres"
    password = getpass("Contraseña (no se ve al escribir): ")
    dbname = input("Nombre de la base [reto_etl]: ").strip() or "reto_etl"
    ENV.write_text(f"PGHOST={host}\nPGPORT={port}\nPGDATABASE={dbname}\nPGUSER={user}\nPGPASSWORD={password}\n", encoding="utf-8")
    print("Archivo .env creado.")

cfg = dotenv_values(ENV)
dbname = cfg.get("PGDATABASE", "reto_etl")

try:
    conn = psycopg2.connect(host=cfg.get("PGHOST", "localhost"), port=cfg.get("PGPORT", "5432"),
                            dbname="postgres", user=cfg.get("PGUSER", "postgres"), password=cfg.get("PGPASSWORD", ""))
except psycopg2.OperationalError as e:
    print("\nNo se pudo conectar a PostgreSQL. Revise que el servicio esté encendido y que usuario/contraseña/puerto sean correctos.")
    print("Si se equivocó, borre el archivo .env y ejecute de nuevo este script.\n")
    print("Detalle:", str(e).strip())
    raise SystemExit(1)

conn.autocommit = True
cur = conn.cursor()
cur.execute("SELECT 1 FROM pg_database WHERE datname = %s", (dbname,))
if cur.fetchone():
    print(f"La base '{dbname}' ya existe. Todo listo.")
else:
    cur.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(dbname)))
    print(f"Base '{dbname}' creada. Todo listo.")
conn.close()
