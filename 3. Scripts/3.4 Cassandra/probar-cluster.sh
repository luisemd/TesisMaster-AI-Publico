#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

lab() { docker compose -f compose.yaml "$@"; }
cql() { lab exec -T nodo1 cqlsh -e "$1"; }
script() { lab exec -T nodo1 cqlsh -f "/entrega/$1"; }

if ! docker info >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
    printf '%s\n' 'Se necesita Docker en ejecución y el complemento Docker Compose.' >&2
    exit 1
fi

lab up -d --wait --wait-timeout 420
status=''
for ((attempt = 1; attempt <= 60; attempt++)); do
    status=$(lab exec -T nodo1 nodetool status)
    if [[ $(grep -c '^UN[[:space:]]' <<< "$status") == 2 ]]; then break; fi
    sleep 2
done
[[ $(grep -c '^UN[[:space:]]' <<< "$status") == 2 ]] || {
    printf '%s\n' 'El laboratorio no reportó dos nodos activos.' >&2
    exit 1
}

script 01_Esquema.cql
cql "ALTER KEYSPACE tesismaster_ai_demo WITH replication = {'class':'NetworkTopologyStrategy','datacenter1':2};"
script 02_Datos.cql
cql 'CREATE TABLE IF NOT EXISTS tesismaster_ai_demo.prueba_replicacion (id text PRIMARY KEY, valor text);'
marker="rep-$(cat /proc/sys/kernel/random/uuid)"
cql "CONSISTENCY ONE; INSERT INTO tesismaster_ai_demo.prueba_replicacion (id, valor) VALUES ('$marker', 'tesismaster');"

report=$(mktemp ./evidencia-cassandra-XXXXXX.txt)
printf 'Cassandra 5.0.9 | %s\n%s\n' "$(date -u +%FT%TZ)" "$status" > "$report"
for node in nodo1 nodo2; do
    found=false
    for ((attempt = 1; attempt <= 15; attempt++)); do
        lab exec -T "$node" nodetool flush tesismaster_ai_demo prueba_replicacion
        if lab exec -T "$node" sh -c \
            "find /var/lib/cassandra/data/tesismaster_ai_demo -path '*/prueba_replicacion-*/*-Data.db' -exec sstabledump {} \; | grep -F '$marker'" \
            >> "$report"; then
            printf 'Marcador confirmado en SSTables de %s.\n' "$node" | tee -a "$report"
            found=true
            break
        fi
        sleep 2
    done
    if [[ $found != true ]]; then
        printf 'El marcador no se pudo ubicar en %s. Evidencia parcial en %s.\n' "$node" "$report" >&2
        exit 1
    fi
done
counts=$(cql 'CONSISTENCY ALL; SELECT count(*) FROM tesismaster_ai_demo.tesis_por_id;')
printf '%s\n' "$counts" | tee -a "$report"
grep -Eq '^[[:space:]]*500[[:space:]]*$' <<< "$counts"
script 03_Consultas.cql | tee -a "$report"
printf 'Evidencia del laboratorio: %s\n' "$report"
