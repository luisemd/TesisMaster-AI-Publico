param([Parameter(Mandatory=$true)][string]$DirectorioOracle,[Parameter(Mandatory=$true)][string]$NombreBase,[Parameter(Mandatory=$true)][string]$RaizProyecto)
$ErrorActionPreference='Stop'
if ($NombreBase -notmatch '^TESISMASTER_XE21C_\d{8}_\d{9}$') { throw 'Indique el nombre base exacto mostrado por SQLPlus, sin extension.' }
$destino=Join-Path $RaizProyecto '4. Backups\Oracle'
New-Item -ItemType Directory -Path $destino -Force | Out-Null
$dmp=Join-Path $DirectorioOracle ($NombreBase+'.dmp')
$log=Join-Path $DirectorioOracle ($NombreBase+'.log')
if (!(Test-Path -LiteralPath $dmp) -or !(Test-Path -LiteralPath $log)) { throw 'No se encontraron ambos archivos; revise ruta y permisos.' }
if ((Get-Item -LiteralPath $dmp).Length -eq 0) { throw 'DMP vacio' }
foreach($f in @($dmp,$log)) { if(Test-Path -LiteralPath (Join-Path $destino (Split-Path $f -Leaf))) { throw 'El archivo destino ya existe; no se sobrescribe.' } }
Copy-Item -LiteralPath $dmp,$log -Destination $destino
Get-Item -LiteralPath (Join-Path $destino ($NombreBase+'.dmp')),(Join-Path $destino ($NombreBase+'.log')) | Select-Object Name,Length
