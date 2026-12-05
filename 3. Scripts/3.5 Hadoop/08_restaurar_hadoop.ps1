param([Parameter(Mandatory=$true)][string]$Archivo)
if(!(Test-Path $Archivo)){throw "Backup no encontrado"}
$fecha=Get-Date -Format "yyyyMMdd_HHmmss"
$destino="/tesismaster_restaurado_$fecha"
docker cp $Archivo "namenode:/tmp/backup_$fecha.tar.gz"
if($LASTEXITCODE -ne 0){throw "Error copiando backup"}
docker exec namenode bash -c "set -e; mkdir -p /tmp/restore_$fecha; tar -xzf /tmp/backup_$fecha.tar.gz -C /tmp/restore_$fecha; hdfs dfs -mkdir -p $destino; hdfs dfs -put /tmp/restore_$fecha/tesismaster/raw $destino/; hdfs dfs -put /tmp/restore_$fecha/tesismaster/procesado $destino/; hdfs dfs -setrep -w 2 $destino; hdfs fsck $destino"
if($LASTEXITCODE -ne 0){throw "Error restaurando backup"}
