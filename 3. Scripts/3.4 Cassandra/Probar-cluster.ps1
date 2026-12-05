[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$compose = Join-Path $PSScriptRoot 'compose.yaml'
$evidencia = Join-Path $PSScriptRoot 'Evidencia_laboratorio.txt'

function Invoke-Lab([string[]]$Arguments) {
    $output = & docker compose -f $compose @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Docker Compose terminó con código $LASTEXITCODE para: $($Arguments[0])"
    }
    $output
}

function Invoke-Cql([string]$Statement) {
    Invoke-Lab @('exec', '-T', 'nodo1', 'cqlsh', '-e', $Statement)
}

Invoke-Lab @('up','-d','--wait','--wait-timeout','420')
$joined = $false
for ($i = 0; $i -lt 60; $i++) {
    $status = Invoke-Lab @('exec','-T','nodo1','nodetool','status')
    if (@($status | Where-Object { $_ -match '^UN\s+' }).Count -eq 2) {
        $joined = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (!$joined) { throw 'El clúster no reportó dos nodos activos.' }

Invoke-Lab @('exec','-T','nodo1','cqlsh','-f','/entrega/01_Esquema.cql')
Invoke-Cql "ALTER KEYSPACE tesismaster_ai_demo WITH replication = {'class':'NetworkTopologyStrategy','datacenter1':2};"
Invoke-Lab @('exec','-T','nodo1','cqlsh','-f','/entrega/02_Datos.cql')

$marker = 'rep-' + [guid]::NewGuid().ToString('N')
Invoke-Cql "CREATE TABLE IF NOT EXISTS tesismaster_ai_demo.prueba_replicacion (id text PRIMARY KEY, valor text);"
Invoke-Cql "CONSISTENCY ONE; INSERT INTO tesismaster_ai_demo.prueba_replicacion (id, valor) VALUES ('$marker', 'tesismaster');"

$report = @("Prueba con Cassandra 5.0.9", "Fecha UTC: $([datetime]::UtcNow.ToString('o'))",
            'Red de dos nodos. Factor de replicación 2.')
$report += $status
$rowFound = @{}
foreach ($node in 'nodo1','nodo2') {
    $rowFound[$node] = $false
    for ($i = 0; $i -lt 15; $i++) {
        Invoke-Lab @('exec','-T',$node,'nodetool','flush','tesismaster_ai_demo','prueba_replicacion')
        # Se inspeccionan los archivos locales del nodo antes de cualquier lectura CQL.
        $inspect = "find /var/lib/cassandra/data/tesismaster_ai_demo -path '*/prueba_replicacion-*/*-Data.db' -exec sstabledump {} \; | grep -F '$marker'"
        $match = & docker compose -f $compose exec -T $node sh -c $inspect
        if ($LASTEXITCODE -eq 0 -and $match) {
            $report += "Marcador encontrado en SSTables locales de $node."
            $rowFound[$node] = $true
            break
        }
        Start-Sleep -Seconds 2
    }
}
if (!$rowFound['nodo1'] -or !$rowFound['nodo2']) {
    throw 'El marcador no se pudo comprobar físicamente en ambos nodos.'
}
$count = Invoke-Cql "CONSISTENCY ALL; SELECT count(*) FROM tesismaster_ai_demo.tesis_por_id;"
if (!($count | Where-Object { $_ -match '^\s*500\s*$' })) {
    throw 'La tabla principal debe devolver 500 tesis.'
}
$report += $count
$report += Invoke-Lab @('exec','-T','nodo1','cqlsh','-f','/entrega/03_Consultas.cql')
$report | Set-Content -LiteralPath $evidencia -Encoding utf8
Get-Item -LiteralPath $evidencia | Select-Object Name,Length
