"""Importa los 6 CSV originales de TesisMaster AI a Oracle (servicio por defecto XEPDB1; cambia con --service).

Requisitos: python -m pip install oracledb
Uso: python importar_datos_oracle.py --csv-dir "C:\\ruta\\a\\1. Datos_Originales_MongoDB"

No almacena contraseñas. Exige tablas destino vacías y hace COMMIT solo
si las 4,831 filas se insertan y verifican correctamente.
"""
import argparse
import csv
from datetime import datetime
from getpass import getpass
from pathlib import Path
import json
import sys
import oracledb

EXPECTED = {"usuarios": 571, "tesis": 500, "avances": 860,
            "revisiones": 800, "reuniones": 600, "referencias": 1500}
ORDER = list(EXPECTED)
TABLE_NAMES = {k: k.upper() for k in ORDER}

# Columnas de Oracle, correspondencia con CSV y columnas de tipo CLOB / TIMESTAMP TZ.
COLUMNS = {
    "usuarios": [("ID", "_id"), ("NOMBRES", "nombres"), ("APELLIDOS", "apellidos"),
                 ("CORREO", "correo"), ("PASSWORD_HASH", "passwordHash"),
                 ("ROL", "rol"), ("UNIVERSIDAD", "universidad"),
                 ("UNIVERSIDAD_ID", "__universidad_id"),
                 ("FECHA_REGISTRO", "fechaRegistro"), ("ACTIVO", "activo")],
    "tesis": [("ID", "_id"), ("TESISTA_ID", "tesistaId"), ("ASESOR_ID", "asesorId"),
              ("TITULO", "titulo"), ("DESCRIPCION", "descripcion"),
              ("LINEA_INVESTIGACION", "lineaInvestigacion"),
              ("NIVEL_ACADEMICO", "nivelAcademico"), ("ESTADO", "estado"),
              ("ETAPA_ACTUAL", "etapaActual"), ("ETAPAS", "etapas"),
              ("FECHA_INICIO", "fechaInicio"), ("FECHA_FINALIZACION", "fechaFinalizacion")],
    "avances": [("ID", "_id"), ("TESIS_ID", "tesisId"), ("ETAPA_ID", "etapaId"),
                ("NUMERO_VERSION", "numeroVersion"), ("DESCRIPCION", "descripcion"),
                ("ARCHIVO_URL", "archivoUrl"), ("FECHA_ENTREGA", "fechaEntrega"),
                ("ESTADO", "estado")],
    "revisiones": [("ID", "_id"), ("AVANCE_ID", "avanceId"),
                   ("ASESOR_ID", "asesorId"), ("OBSERVACIONES", "observaciones"),
                   ("DECISION", "decision"), ("FECHA_REVISION", "fechaRevision")],
    "reuniones": [("ID", "_id"), ("TESIS_ID", "tesisId"), ("ASESOR_ID", "asesorId"),
                  ("FECHA_HORA", "fechaHora"), ("MODALIDAD", "modalidad"),
                  ("ESTADO", "estado"), ("TEMAS", "temas"), ("ACUERDOS", "acuerdos")],
    "referencias": [("ID", "_id"), ("TESIS_ID", "tesisId"),
                    ("TIPO_FUENTE", "tipoFuente"), ("AUTORES", "autores"),
                    ("TITULO", "titulo"), ("ANIO", "anio"),
                    ("PUBLICACION", "publicacion"), ("DOI", "doi"),
                    ("URL", "url"), ("METADATOS", "metadatos"),
                    ("REFERENCIA_APA", "referenciaApa")],
}
CLOB = {"DESCRIPCION", "ETAPAS", "OBSERVACIONES", "TEMAS", "ACUERDOS",
        "AUTORES", "METADATOS", "REFERENCIA_APA"}
TZ = {"FECHA_REGISTRO", "FECHA_INICIO", "FECHA_FINALIZACION",
      "FECHA_ENTREGA", "FECHA_REVISION", "FECHA_HORA"}
INT = {"ETAPA_ACTUAL", "NUMERO_VERSION", "ANIO", "UNIVERSIDAD_ID"}
JSON_COLUMNS = {"ETAPAS", "TEMAS", "ACUERDOS", "AUTORES", "METADATOS"}


def read_csvs(csv_dir):
    data = {}
    for name, expected in EXPECTED.items():
        path = csv_dir / (name + ".csv")
        if not path.is_file():
            raise ValueError(f"No se encontró {path}")
        with path.open("r", encoding="utf-8-sig", newline="") as fh:
            reader = csv.DictReader(fh)
            needed = {source for _, source in COLUMNS[name] if not source.startswith("__")}
            missing = needed - set(reader.fieldnames or [])
            if missing:
                raise ValueError(f"{name}.csv: faltan columnas {sorted(missing)}")
            rows = list(reader)
        if len(rows) != expected:
            raise ValueError(f"{name}.csv tiene {len(rows)} filas (esperadas {expected})")
        ids = [r["_id"] for r in rows]
        if any(len(x) != 24 for x in ids) or len(set(ids)) != len(ids):
            raise ValueError(f"{name}.csv contiene ID inválido o repetido")
        data[name] = rows
        print(f"CSV correcto: {name} = {len(rows)}")
    return data


def validate_relations(data):
    users = {r["_id"]: r for r in data["usuarios"]}
    theses = {r["_id"]: r for r in data["tesis"]}
    advances = {r["_id"]: r for r in data["avances"]}
    for r in data["tesis"]:
        for field in ("tesistaId", "asesorId"):
            if r[field] not in users:
                raise ValueError(f"TESIS {r['_id']} referencia {field} inexistente")
    for r in data["avances"]:
        if r["tesisId"] not in theses:
            raise ValueError("AVANCES tiene tesisId sin tesis")
    for r in data["revisiones"]:
        if r["avanceId"] not in advances or r["asesorId"] not in users:
            raise ValueError("REVISIONES tiene avanceId o asesorId sin referencia")
    for name in ("reuniones", "referencias"):
        for r in data[name]:
            if r["tesisId"] not in theses:
                raise ValueError(f"{name.upper()} tiene tesisId sin referencia")
            if name == "reuniones" and r["asesorId"] not in users:
                raise ValueError("REUNIONES tiene asesorId sin referencia")
    print("Integridad referencial de CSV comprobada")


def parse_value(column, raw, name, record_id):
    if raw is None or raw == "":
        return None
    if column in TZ:
        try:
            result = datetime.fromisoformat(raw.replace("Z", "+00:00"))
            if result.tzinfo is None:
                raise ValueError("sin zona horaria")
            return result
        except ValueError as exc:
            raise ValueError(f"{name}/{record_id}/{column}: fecha inválida {raw!r}: {exc}") from exc
    if column in INT:
        return int(raw)
    if column in JSON_COLUMNS:
        try:
            json.loads(raw)
        except json.JSONDecodeError as exc:
            raise ValueError(f"{name}/{record_id}/{column}: JSON inválido: {exc}") from exc
    return raw


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--csv-dir", type=Path, required=True, help="Carpeta de seis CSV originales")
    ap.add_argument("--host", default="localhost")
    ap.add_argument("--port", type=int, default=1521)
    ap.add_argument("--service", default="XEPDB1", help="Servicio/PDB de la instalación (XEPDB1 en Oracle XE; FREEPDB1 en Oracle Free)")
    args = ap.parse_args()
    data = read_csvs(args.csv_dir)
    validate_relations(data)
    pw = getpass("Contraseña Oracle TESISMASTER_AI: ")
    dsn = f"{args.host}:{args.port}/{args.service}"
    with oracledb.connect(user="TESISMASTER_AI", password=pw, dsn=dsn) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT USER FROM dual")
            actual_user = cur.fetchone()[0]
            if actual_user != "TESISMASTER_AI":
                raise ValueError(f"Usuario incorrecto: {actual_user}")
            cur.execute("SELECT UNIVERSIDAD_ID, NOMBRE FROM UNIVERSIDADES")
            universities = {name.strip(): id_ for id_, name in cur.fetchall()}
            if len(universities) != 5:
                raise ValueError("La tabla UNIVERSIDADES debe tener exactamente cinco filas")
            for name in ORDER:
                cur.execute(f"SELECT COUNT(*) FROM {TABLE_NAMES[name]}")
                n = cur.fetchone()[0]
                if n:
                    raise ValueError(f"{name.upper()} ya tiene {n} filas; se cancela para evitar duplicados")
            print("Destino correcto y seis tablas vacías; comenzando transacción")
            try:
                for name in ORDER:
                    columns = COLUMNS[name]
                    colnames = ", ".join(c for c, _ in columns)
                    params = ", ".join(":" + c for c, _ in columns)
                    sql = f"INSERT INTO {TABLE_NAMES[name]} ({colnames}) VALUES ({params})"
                    # Tipos explícitos para JSON/CLOB y fechas con zona horaria.
                    types = {}
                    for col, _ in columns:
                        if col in CLOB:
                            types[col] = oracledb.DB_TYPE_CLOB
                        elif col in TZ:
                            types[col] = oracledb.DB_TYPE_TIMESTAMP_TZ
                    cur.setinputsizes(**types)
                    batch = []
                    for item in data[name]:
                        record = {}
                        for col, src in columns:
                            if src == "__universidad_id":
                                original = item["universidad"].strip()
                                if original not in universities:
                                    raise ValueError(f"Universidad no encontrada: {original!r} en usuario {item['_id']}")
                                record[col] = universities[original]
                            else:
                                record[col] = parse_value(col, item[src], name, item["_id"])
                        batch.append(record)
                    # Insertar en lotes pequeños reduce el consumo de memoria.
                    for start in range(0, len(batch), 100):
                        cur.executemany(sql, batch[start:start + 100])
                    cur.execute(f"SELECT COUNT(*) FROM {TABLE_NAMES[name]}")
                    n = cur.fetchone()[0]
                    if n != EXPECTED[name]:
                        raise ValueError(f"{name}: se cargaron {n}, se esperaban {EXPECTED[name]}")
                    print(f"Cargados y comprobados {name.upper()}: {n}")
                print("TOTAL: 4831 filas. Verificación satisfactoria.")
                confirmation = input("Escribe CONFIRMAR para guardar (cualquier otro valor revierte): ").strip()
                if confirmation != "CONFIRMAR":
                    conn.rollback()
                    print("ROLLBACK: no se guardaron los registros")
                    return
                conn.commit()
                print("COMMIT COMPLETADO: los 4831 registros fueron guardados")
            except Exception:
                conn.rollback()
                print("ERROR: se ejecutó ROLLBACK. Revisa el error y no repitas sin corregirlo.", file=sys.stderr)
                raise


if __name__ == "__main__":
    try:
        main()
    except (ValueError, oracledb.Error) as exc:
        print(f"FALLO: {exc}", file=sys.stderr)
        sys.exit(1)
