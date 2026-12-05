$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Path notebooks -Force | Out-Null
$existe = docker ps -a --filter "name=^/tm_jupyter$" --format "{{.Names}}"
if ($existe) { docker start tm_jupyter } else { docker run -d --name tm_jupyter --network tesismaster_hadoop_default --memory=3g --cpus=2 -p 127.0.0.1:8888:8888 -v "${PSScriptRoot}\notebooks:/home/jovyan/work" quay.io/jupyter/pyspark-notebook:spark-3.5.3 }
docker logs --tail 30 tm_jupyter
