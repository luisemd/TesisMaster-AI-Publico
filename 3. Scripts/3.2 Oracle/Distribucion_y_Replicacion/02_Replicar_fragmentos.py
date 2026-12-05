"""Copia asincronica por sondeo de TESIS a dos nodos Oracle dedicados.
No cambia la fuente. Cada destino se sustituye en una transaccion local.
"""
import argparse
import getpass
import time
from datetime import datetime, timezone
import oracledb

COLS = ("ID,TESISTA_ID,ASESOR_ID,TITULO,DESCRIPCION,LINEA_INVESTIGACION,"
        "NIVEL_ACADEMICO,ESTADO,ETAPA_ACTUAL,ETAPAS,FECHA_INICIO,FECHA_FINALIZACION")

def connect(label):
    dsn = input(f"{label} host:puerto/servicio: ").strip()
    user = input(f"{label} usuario: ").strip()
    return oracledb.connect(user=user, password=getpass.getpass(f"{label} clave: "), dsn=dsn)

def identity(conn):
    with conn.cursor() as cur:
        cur.execute("SELECT SYS_CONTEXT('USERENV','DB_UNIQUE_NAME'), SYS_CONTEXT('USERENV','CON_NAME'), SYS_CONTEXT('USERENV','SESSION_USER') FROM DUAL")
        return cur.fetchone()

def read_source(conn):
    with conn.cursor() as cur:
        # Mantener la lectura de una sola sentencia (consistencia Oracle).
        # Convertir timestamps a texto con offset para no perder la zona horaria
        # en la conversion de datetime del controlador.
        columns = COLS.split(',')
        columns[-2:] = [f"TO_CHAR({c}, 'YYYY-MM-DD HH24:MI:SS.FF6 TZH:TZM')" for c in columns[-2:]]
        cur.execute('SELECT ' + ','.join(columns) + ' FROM TESIS ORDER BY ID')
        return [tuple(x.read() if isinstance(x, oracledb.LOB) else x for x in row) for row in cur]

def replace(conn, rows):
    with conn.cursor() as cur:
        cur.execute('DELETE FROM TESIS_FRAGMENTO')
        cur.setinputsizes(None,None,None,None,oracledb.DB_TYPE_CLOB,None,None,None,None,oracledb.DB_TYPE_CLOB,None,None)
        placeholders = [f':{i}' for i in range(1, 11)] + [f"TO_TIMESTAMP_TZ(:{i}, 'YYYY-MM-DD HH24:MI:SS.FF6 TZH:TZM')" for i in (11,12)]
        if rows:
            cur.executemany('INSERT INTO TESIS_FRAGMENTO (' + COLS + ') VALUES (' + ','.join(placeholders) + ')', rows)
        cur.execute('SELECT COUNT(*) FROM TESIS_FRAGMENTO')
        if cur.fetchone()[0] != len(rows):
            raise RuntimeError('Conteo inconsistente; no confirmar')

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--intervalo', type=int, default=30)
    parser.add_argument('--una-vez', action='store_true')
    args = parser.parse_args()
    if args.intervalo < 1:
        parser.error('intervalo debe ser positivo')
    with connect('ORIGEN') as src, connect('NODO A') as a, connect('NODO B') as b:
        ids = [identity(c) for c in (src,a,b)]
        print('Identidades:', ids)
        if len(set(ids)) != 3:
            raise RuntimeError('Se requieren tres esquemas/conexiones diferentes')
        if any(x[2] == ids[0][2] for x in ids[1:]):
            print('Aviso: mismo nombre de usuario en otro contenedor/base; verificar endpoints.')
        if input('Confirmar que A y B son destinos dedicados y descartables (SI): ') != 'SI':
            return
        while True:
            try:
                rows = read_source(src)
                ra = [r for r in rows if r[7] == 'en_desarrollo']
                rb = [r for r in rows if r[7] != 'en_desarrollo']
                replace(a, ra)
                replace(b, rb)
                a.commit(); b.commit()
                print(datetime.now(timezone.utc).isoformat(), f'origen={len(rows)} A={len(ra)} B={len(rb)}', flush=True)
            except Exception:
                a.rollback(); b.rollback()
                raise  # reiniciar manualmente tras resolver error; recarga idempotente
            if args.una_vez:
                break
            time.sleep(args.intervalo)

if __name__ == '__main__':
    main()
