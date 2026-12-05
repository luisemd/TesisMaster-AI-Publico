$p=$PSScriptRoot
$fecha=Get-Date -Format "yyyyMMdd_HHmmss"
$b="$p\Backups\Hadoop_$fecha"
New-Item -ItemType Directory -Path $b -Force | Out-Null
docker exec namenode bash -c "mkdir -p /tmp/tm_backup_$fecha && hdfs dfs -get /tesismaster /tmp/tm_backup_$fecha/ && tar -czf /tmp/Hadoop_$fecha.tar.gz -C /tmp/tm_backup_$fecha tesismaster"
if($LASTEXITCODE -ne 0){throw "Error creando respaldo"}
docker cp "namenode:/tmp/Hadoop_$fecha.tar.gz" "$b\Hadoop_$fecha.tar.gz"
if($LASTEXITCODE -ne 0){throw "Error copiando respaldo"}
Copy-Item "$p\config","$p\docker-compose.yml" $b
Get-FileHash "$b\Hadoop_$fecha.tar.gz" -Algorithm SHA256 | Format-List
