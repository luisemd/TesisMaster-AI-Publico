# TesisMaster AI en Apache Cassandra

El esquema parte del modelo por consultas de la entrega actualizada. La carga deriva del respaldo BSON de MongoDB y conserva los ObjectId como texto. Contiene 571 usuarios y 500 tesis distintas. Los datos de cuentas del catálogo se exportan sin hashes.

## Ejecutar en Cassandra 5

Desde un entorno con Cassandra y cqlsh, ejecuta los archivos con cqlsh -f en orden 01, 02, 03 y 05. El keyspace de prueba usa NetworkTopologyStrategy con RF=1 para un nodo llamado datacenter1. Si el nombre del centro de datos es distinto, revisa primero system.local y ajusta el esquema.

## Laboratorio Docker de dos nodos

Con un motor Docker activo y Docker Compose disponible, ejecuta Probar-cluster.ps1 desde PowerShell o bash probar-cluster.sh desde Ubuntu. Usa Cassandra 5.0.9, levanta dos nodos sin publicar puertos, configura RF=2, carga los datos y escribe un archivo de evidencia al verificar el marcador en ambos nodos y las 500 tesis. La ejecución en Docker queda pendiente en esta PC.

Al terminar, docker compose down detiene el laboratorio y conserva sus volúmenes.

## Interfaz de DbGate en Ubuntu

Después de cargar los datos, ejecuta sudo docker compose -f compose.yaml -f compose.dbgate.yaml up -d dbgate. Abre http://localhost:3000 en Firefox dentro de Ubuntu y elige TesisMaster Cassandra. La interfaz escucha solo en el loopback de Ubuntu. La conexión de la interfaz a Cassandra usa la red interna de Compose.

Para detener los tres servicios y conservar los volúmenes, usa los dos archivos: sudo docker compose -f compose.yaml -f compose.dbgate.yaml down.

Ejecuta 04 con un usuario administrador y une cada rol a una cuenta de laboratorio antes de probar permisos efectivos. Para replicación se necesita un clúster con nodos separados y un factor de replicación superior a uno. Los conteos del archivo 05 son comprobaciones del laboratorio con este volumen de datos.

Para probar el respaldo lógico, detén las escrituras de la app, crea una carpeta vacía backup_csv en el directorio actual y ejecuta 06. Conserva 01 junto con los CSV. En una instancia de prueba separada, crea la estructura con 01, ejecuta 07 desde el directorio que contiene backup_csv y compara los conteos con 05.

## Nulos

`02_Datos.cql` ya no inserta valores `null` (antes había 4 360, que crean marcas de borrado en Cassandra): las columnas sin valor se omiten del INSERT (`archivo_url`, `doi`, `url`, `fecha_finalizacion`).

## Conteos esperados de la carga

- usuarios_por_id · 571
- tesis_por_id · 500
- tesis_por_tesista · 500
- tesis_por_asesor · 500
- usuarios_por_universidad · 571
- avances_por_tesis · 860
- revisiones_por_avance · 800
- reuniones_por_tesis · 600
- referencias_por_tesis · 1500

Las tablas por asesor y por tesista son proyecciones de las mismas tesis. Si se modifica un registro, la aplicación debe actualizar las proyecciones que le correspondan.

[Instalación de Apache Cassandra](https://cassandra.apache.org/doc/latest/cassandra/installing/installing.html)
