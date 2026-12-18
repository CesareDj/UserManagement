<#
.SYNOPSIS
	Dice en qué estado está el repositorio: rama, merge a medias, cambios sin comitear y
	distancia con el remoto.

.DESCRIPTION
	Es el único git que necesita el programador: en vez de componer comandos, llama a este script
	y lee el resultado. El analista lo llama antes de proponer nada y antes de dar por hecho
	cualquier comando, porque el estado es lo que decide qué preguntar.

	No modifica nada: ni add, ni commit, ni stash, ni fetch. Sólo lee lo que ya está en disco,
	así que la distancia con origin/develop se mide contra la última copia descargada y no
	contra el servidor.

	Devuelve 0 aunque haya trabajo pendiente: el estado no es un error.

.PARAMETER Quiet
	Una sola línea, para encadenar con otras comprobaciones.

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\estado.ps1

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\estado.ps1 -Quiet
#>
[CmdletBinding()]
param(
	[switch] $Quiet
)

$ErrorActionPreference = 'Stop'

$raiz = (& git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($raiz)) {
	Write-Host '[ERROR] No es un repositorio git.' -ForegroundColor Red
	exit 2
}
$raiz = ($raiz -join '').Trim()

$rama = (& git -C $raiz branch --show-current 2>$null)
$rama = if ($rama) { ($rama -join '').Trim() } else { '' }

$mergeEnCurso = $false
$enConflicto = @()
$rutaMerge = (& git -C $raiz rev-parse --git-path MERGE_HEAD 2>$null)
if ($LASTEXITCODE -eq 0 -and $rutaMerge) {
	$rutaMerge = ($rutaMerge -join '').Trim()
	$mergeEnCurso = Test-Path -LiteralPath (Join-Path $raiz $rutaMerge)
	if ($mergeEnCurso) {
		$enConflicto = @(& git -C $raiz diff --name-only --diff-filter=U 2>$null)
	}
}

$sucios = @()
foreach ($linea in @(& git -C $raiz status --porcelain=v1 --untracked-files=all 2>$null)) {
	if (-not [string]::IsNullOrWhiteSpace($linea)) { $sucios += $linea }
}

function Get-Distancia {
	param([string] $Referencia)

	$verifica = (& git -C $raiz rev-parse --verify --quiet $Referencia 2>$null)
	if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($verifica)) { return $null }

	$cuenta = (& git -C $raiz rev-list --left-right --count "$Referencia...HEAD" 2>$null)
	if ($LASTEXITCODE -ne 0 -or -not $cuenta) { return $null }

	$partes = (($cuenta -join ' ').Trim()) -split '\s+'
	if ($partes.Count -lt 2) { return $null }

	return [pscustomobject]@{ Detras = [int]$partes[0]; Delante = [int]$partes[1] }
}

$upstream = (& git -C $raiz rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>$null)
$upstream = if ($LASTEXITCODE -eq 0 -and $upstream) { ($upstream -join '').Trim() } else { '' }

$conRemoto = $null
if ($upstream) { $conRemoto = Get-Distancia -Referencia $upstream }
$conDevelop = Get-Distancia -Referencia 'origin/develop'

$ultimo = (& git -C $raiz log -1 --pretty=format:'%h %s' 2>$null)
$ultimo = if ($ultimo) { ($ultimo -join '').Trim() } else { '(sin commits)' }

if ($Quiet) {
	$marca = if ($mergeEnCurso) { 'MERGE' } elseif ($sucios.Count -gt 0) { 'SUCIO' } else { 'LIMPIO' }
	$nombreRama = if ($rama) { $rama } else { '(HEAD suelto)' }
	Write-Host ("{0}  {1}  {2} cambio(s)" -f $marca, $nombreRama, $sucios.Count)
	exit 0
}

Write-Host ''
Write-Host "Repositorio : $($raiz.Replace('/', '\'))"
if ($rama) {
	Write-Host "Rama        : $rama"
}
else {
	Write-Host 'Rama        : (HEAD suelto: no estás en ninguna rama)' -ForegroundColor Yellow
}
Write-Host "Último      : $ultimo"

if ($mergeEnCurso) {
	Write-Host ''
	Write-Host '[ALTO] Hay un merge a medias. Hasta que se termine o se aborte no se cambia de rama:' -ForegroundColor Red
	if ($enConflicto.Count -gt 0) {
		Write-Host '  Ficheros en conflicto:' -ForegroundColor Red
		foreach ($c in $enConflicto) { Write-Host "    - $c" -ForegroundColor Red }
	}
	Write-Host '  ours   = la rama en la que estás (lo tuyo)' -ForegroundColor DarkGray
	Write-Host '  theirs = lo que llega (develop)' -ForegroundColor DarkGray
}
else {
	Write-Host 'Merge       : no'
}

Write-Host ''
if ($sucios.Count -eq 0) {
	Write-Host 'Sin comitear: nada' -ForegroundColor Green
}
else {
	Write-Host "Sin comitear: $($sucios.Count) fichero(s)"
	foreach ($s in $sucios) { Write-Host "  $s" -ForegroundColor DarkGray }
}

Write-Host ''
if ($upstream) {
	$texto = if ($conRemoto) { "delante $($conRemoto.Delante) / detrás $($conRemoto.Detras)" } else { 'sin calcular' }
	Write-Host "Remoto      : $upstream  ($texto)"
}
else {
	Write-Host 'Remoto      : esta rama no tiene upstream (nunca se ha subido)' -ForegroundColor Yellow
}

if ($conDevelop) {
	Write-Host "Develop     : delante $($conDevelop.Delante) / detrás $($conDevelop.Detras) respecto a origin/develop"
}
else {
	Write-Host 'Develop     : no hay origin/develop local; hay que hacer fetch' -ForegroundColor Yellow
}
Write-Host ''

exit 0
