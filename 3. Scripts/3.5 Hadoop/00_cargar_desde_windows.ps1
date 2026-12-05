$ErrorActionPreference = 'Stop'
$p = $PSScriptRoot
function Verificar { if ($LASTEXITCODE -ne 0) { throw 'Fallo de Docker/HDFS; revisar salida anterior.' } }
docker exec namenode mkdir -p /tmp/tesismaster
Verificar
docker cp "$p\datos_hdfs" namenode:/tmp/tesismaster/
Verificar
docker cp "$p\01_cargar_hdfs.sh" namenode:/tmp/tesismaster/01_cargar_hdfs.sh
Verificar
docker exec namenode bash -c "cd /tmp/tesismaster && sed -i 's/\r$//' 01_cargar_hdfs.sh && bash 01_cargar_hdfs.sh"
Verificar
docker exec namenode hdfs fsck /tesismaster/raw
Verificar
