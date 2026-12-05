# Fragmentación y replicación asincrónica PostgreSQL

Complemento del proyecto: conserva la partición local por universidad y las siete tablas originales. La tabla `tesismaster_ai.tesis` se distribuye por estado mediante publicaciones filtradas de replicación lógica nativa (PostgreSQL 15 o superior). Nodo A: `en_desarrollo`; nodo B: todo otro estado, incluido NULL. Cada nodo recibe una copia de su fragmento; la fuente conserva el conjunto completo. No es alta disponibilidad de toda la BD ni replicación entre gestores.

## Preparación (para la etapa de pruebas)
- Tres instancias PostgreSQL independientes, o contenedores con puertos/volúmenes distintos; origen existente y dos destinos vacíos. Bases distintas en una sola instancia no demuestran distribución física.
- En origen habilitar `wal_level=logical`, suficientes `max_replication_slots` y `max_wal_senders`, y permitir las conexiones de los destinos mediante `pg_hba.conf` con SCRAM. Reiniciar si corresponde. No añadir reglas trust. El usuario de conexión necesita LOGIN, REPLICATION, USAGE sobre esquema y SELECT en tesis para copia inicial. Un administrador puede configurar una cuenta dedicada, con contraseña introducida localmente (`\password` en psql).
- Usar conexiones TLS cuando corresponda; guardar contraseñas en un passfile protegido accesible por el proceso PostgreSQL del destino, nunca dentro del repositorio. Crear suscripciones con administrador autorizado. No ejecutar sobre tablas destino existentes.

## Orden
1. Ejecutar 01 en la BD origen; modifica REPLICA IDENTITY de tesis y crea dos publicaciones (una sola vez).
2. Ejecutar 02 en cada destino vacío.
3. En cada destino ejecutar su script correspondiente con psql, pasando `-v origen_conn="host=HOST_ORIGEN port=5432 dbname=BD_ORIGEN user=USUARIO_REPL passfile=RUTA_EN_SERVIDOR_DESTINO"`. Usar `-f` con la ruta del script. No crear slots en el mismo clúster origen/destino mediante este procedimiento.
4. Ejecutar 05 en ambos destinos; comparar conteos e IDs con la fuente una vez sincronizada (estado de relación `r`). Para demostrar cambios de estado, usar datos de prueba autorizados y verificar el traslado entre fragmentos; no alterar datos originales hasta la fase de validación.

Los datos existentes pueden pertenecer todos a `en_desarrollo`: B vacío es un resultado válido, no evidencia de tráfico en ambos nodos. Los cambios cruzados entre publicaciones son eventualmente consistentes, no atómicos entre destinos. Evitar escrituras directas en destinos. Monitorear slots y crecimiento WAL. Los scripts no se han ejecutado; requieren configuración y pruebas reales. La cuenta de replicación y los nodos se configuran durante el laboratorio.
