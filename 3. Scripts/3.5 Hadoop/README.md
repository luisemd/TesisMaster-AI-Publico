# TesisMaster AI | Hadoop y Spark SQL

## Entorno comprobado en la laptop
Hadoop 3.3.6 (`apache/hadoop:3` al momento de la prueba), NameNode, dos DataNodes, ResourceManager y NodeManager. HDFS RF=2 y volúmenes persistentes; Spark 3.5.3 en modo `local[2]` dentro de JupyterLab. No se ejecutaron aplicaciones Spark en YARN ni consultas Hive. La red y los nodos son virtuales sobre un solo host físico.

## Reproducción (Windows PowerShell)
1. Desde `3.5 Hadoop`, validar `docker compose config --quiet` y arrancar `docker compose up -d`. Si hay contenedores con nombres iguales, no borrarlos: verificar su proyecto y reutilizarlos o detenerlos antes de crear un laboratorio independiente. No ejecutar `down -v`.
2. Verificar `docker exec namenode hdfs dfsadmin -report` (dos DataNodes) y `docker exec resourcemanager yarn node -list`.
3. Ejecutar `powershell -ExecutionPolicy Bypass -File .\00_cargar_desde_windows.ps1` (carga o reemplaza los siete CSV de `/tesismaster/raw`).
4. Ejecutar `powershell -ExecutionPolicy Bypass -File .\06_usuarios_permisos.ps1`.
5. Ejecutar `powershell -ExecutionPolicy Bypass -File .\05_iniciar_jupyter.ps1`. Abrir http://localhost:8888/lab. Usar token de los logs del contenedor; no guardar el token en GitHub. Si ya existe tm_jupyter, comprobar que la carpeta montada sea la del proyecto y que pertenezca a `tesismaster_hadoop_default`.
6. Abrir `work/TesisMaster_AI_Hadoop.ipynb` y ejecutar las celdas en orden. La celda de restauración es opcional y requiere que exista la ruta restaurada. No ejecutar sobre producción.
7. Verificar http://localhost:9870/explorer.html#/tesismaster/procesado y `docker exec namenode hdfs fsck /tesismaster/procesado`.

## Resultados comprobados durante las pruebas originales
- 7 CSV, 4 836 registros, 7 bloques con RF=2.
- C1: cinco universidades con 100 tesis cada una. C2: 860 avances, 440 aprobados, 360 observados y 60 pendientes. C3: diez asesores del ranking.
- Tres resultados Parquet, 20 filas agregadas, RF=2 tras corrección de la configuración del cliente Spark.
- Permisos HDFS SIMPLE: hadoop es propietario de raw; jovyan lee raw y escribe procesado. Prueba de escritura en raw denegada. No es autenticación fuerte.
- Respaldo lógico `Hadoop_20261203_005301.tar.gz`: restauración de 13 archivos, 10 bloques y RF=2, sin bloques perdidos o corruptos. No recupera automáticamente permisos/propietarios. Reconfigurarlos para una recuperación de producción.

## Respaldo y recuperación
`07_backup_hadoop.ps1` crea TAR.GZ y copia config; `08_restaurar_hadoop.ps1 -Archivo RUTA` restaura en `/tesismaster_restaurado_FECHA`. Ajustar esa ruta en la celda opcional. Las pruebas previas usaron `/tesismaster_restaurado`. HDFS: http://localhost:9870; YARN: http://localhost:8088. Los archivos HiveQL de `Hive_Alternativo` no se ejecutaron.

## Alcance y seguridad
El notebook limpio y el nuevo lanzador de carga se han revisado estáticamente, pero no se han reejecutado como paquete. Los scripts existentes fueron derivados de comandos probados; no se certifica una instalación nueva. No publicar CSV, dumps, hashes ni credenciales en repositorios públicos sin autorización. Usar repositorio privado o datos debidamente saneados. El volumen de RAM requiere detener otros laboratorios cuando sea necesario.
