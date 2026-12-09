<#
.SYNOPSIS
	Lista las tareas de punto que hay, cruzadas con el estado del plan.

.DESCRIPTION
	Cada tarea vive en docs\tareas\P1-nnn.md y su nombre es el identificador del punto, así que
	el plan y la tarea se encuentran sin listas intermedias: el punto P1-324 tiene su tarea en
	P1-324.md, sin que nadie tenga que decir cuál es cuál.

	Este script recorre esas tareas, busca el estado de cada punto en las tablas de §1 de
	PLAN.md y saca una línea por tarea, diciendo cuál es la siguiente que toca ejecutar.

	No modifica nada: sólo lee e informa.

.PARAMETER tareasPath
	Carpeta de las tareas. Por defecto, docs\tareas en la raíz del repositorio.

.PARAMETER PlanPath
	Ruta del documento de plan. Por defecto, PLAN.md en la raíz del repositorio.

.PARAMETER Pendientes
	Sólo las tareas cuyo punto sigue en «⏳ pendiente».

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
#>
[CmdletBinding()]
param(
	[string] $tareasPath,
	[string] $PlanPath,
	[switch] $Pendientes
)

$ErrorActionPreference = 'Stop'

$raiz = Split-Path -Parent $PSScriptRoot
if (-not $PlanPath) { $PlanPath = Join-Path $raiz 'PLAN.md' }
if (-not $tareasPath) { $tareasPath = Join-Path $raiz 'docs\tareas' }

if (-not (Test-Path -LiteralPath $PlanPath)) {
	Write-Host "[ERROR] No encuentro el plan: $PlanPath" -ForegroundColor Red
	exit 1
}

# Estado de cada punto según las tablas de §1. La primera aparición manda: §1 va antes que §8.
$estados = @{}
foreach ($linea in [System.IO.File]::ReadAllLines($PlanPath)) {
	if ($linea -notmatch '^\|\s*(P1-\d+)\s*\|') { continue }
	$campos = $linea.Split('|')
	if ($campos.Count -lt 9) { continue }
	$id = $campos[1].Trim()
	if (-not $estados.ContainsKey($id)) { $estados[$id] = $campos[7].Trim() }
}

if (-not (Test-Path -LiteralPath $tareasPath)) {
	Write-Host "No hay carpeta de tareas ($tareasPath). Nada que ejecutar."
	exit 0
}

$ficheros = @(Get-ChildItem -LiteralPath $tareasPath -Filter 'P1-*.md' -File | Sort-Object Name)
if ($ficheros.Count -eq 0) {
	Write-Host "No hay tareas en $tareasPath. Nada que ejecutar."
	exit 0
}

$filas = @()
foreach ($f in $ficheros) {
	$id = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
	$texto = [System.IO.File]::ReadAllText($f.FullName)
	$renglones = $texto -split "`r?`n"

	$titulo = ''
	foreach ($l in $renglones) {
		if ($l -match '^#\s+(.+)$') { $titulo = $Matches[1].Trim(); break }
	}
	# El título suele empezar por el propio identificador; ya se imprime aparte.
	if ($titulo.StartsWith($id)) {
		$titulo = $titulo.Substring($id.Length).TrimStart([char[]]@(' ', ':', '-', [char]0x2014, [char]0x2013))
	}

	$donde = ''
	foreach ($l in $renglones) {
		if ($l -match '^\*\*Dónde\*\*:\s*(.+)$') {
			$valor = $Matches[1]
			if ($valor -match '`([^`]+)`') { $donde = $Matches[1] } else { $donde = $valor.Trim() }
			break
		}
	}

	if ($estados.ContainsKey($id)) { $estado = $estados[$id] } else { $estado = '(sin punto en el plan)' }

	$filas += [pscustomobject]@{
		Punto  = $id
		Estado = $estado
		Donde  = $donde
		Titulo = $titulo
	}
}

$soloPendientes = @($filas | Where-Object { $_.Estado -like '*pendiente*' })
$mostrar = if ($Pendientes) { $soloPendientes } else { $filas }

Write-Host ''
if ($mostrar.Count -eq 0) {
	Write-Host 'No hay tareas pendientes. Nada que ejecutar.' -ForegroundColor Green
	exit 0
}

foreach ($r in $mostrar) {
	if ($r.Estado -like '*hecho*') {
		$marca = 'hecha    '
		$color = 'DarkGray'
	}
	elseif ($r.Estado -like '*pendiente*') {
		$marca = 'PENDIENTE'
		$color = 'Yellow'
	}
	else {
		$marca = 'sin plan '
		$color = 'Red'
	}
	Write-Host ("  [{0}] {1}  {2}" -f $marca, $r.Punto, $r.Titulo) -ForegroundColor $color
	if ($r.Donde) { Write-Host ("              {0}" -f $r.Donde) -ForegroundColor DarkGray }
}

Write-Host ''
Write-Host ("Total: {0} tarea(s). Pendientes: {1}." -f $filas.Count, $soloPendientes.Count)

$huerfanas = @($filas | Where-Object { $_.Estado -eq '(sin punto en el plan)' })
if ($huerfanas.Count -gt 0) {
	Write-Host ''
	Write-Host 'Ojo: hay tareas sin punto en el plan. O falta el punto, o sobra la tarea:' -ForegroundColor Red
	foreach ($h in $huerfanas) { Write-Host ("  - {0} (docs\tareas\{0}.md)" -f $h.Punto) -ForegroundColor Red }
}

if ($soloPendientes.Count -gt 0) {
	$siguiente = $soloPendientes[0]
	Write-Host ''
	Write-Host ("Siguiente: {0}  ->  docs\tareas\{0}.md" -f $siguiente.Punto) -ForegroundColor Cyan
}

exit 0
