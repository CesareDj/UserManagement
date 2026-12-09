<#
.SYNOPSIS
	Lista las tareas de punto que hay, cruzadas con el estado del plan.

.DESCRIPTION
	Cada tarea vive en docs\tareas\P1-nnn.md y su nombre es el identificador del punto, así que
	el plan y la tarea se encuentran sin listas intermedias: el punto P1-324 tiene su tarea en
	P1-324.md, sin que nadie tenga que decir cuál es cuál.

	Este script recorre esas tareas, busca el estado de cada punto en las tablas de §1 de
	PLAN.md y saca una línea por tarea, diciendo cuál es la siguiente que toca ejecutar.

	La carpeta es el estado. Una tarea abierta está en docs\tareas\ y se puede ejecutar; una
	cerrada está en docs\tareas\finalizadas\ y no se ejecuta nunca: se conserva como registro
	del cambio. Por eso, por defecto, sólo se listan las abiertas.

	No modifica nada: sólo lee e informa.

.PARAMETER tareasPath
	Carpeta de las tareas. Por defecto, docs\tareas en la raíz del repositorio.

.PARAMETER PlanPath
	Ruta del documento de plan. Por defecto, PLAN.md en la raíz del repositorio.

.PARAMETER Pendientes
	Sólo las tareas abiertas cuyo punto sigue en «⏳ pendiente».

.PARAMETER Todas
	Lista también las de docs\tareas\finalizadas\. Sin este modificador sólo salen las abiertas,
	que son las únicas que se pueden ejecutar.

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Todas
#>
[CmdletBinding()]
param(
	[string] $tareasPath,
	[string] $PlanPath,
	[switch] $Pendientes,
	[switch] $Todas
)

$ErrorActionPreference = 'Stop'

$raiz = Split-Path -Parent $PSScriptRoot
if (-not $PlanPath) { $PlanPath = Join-Path $raiz 'PLAN.md' }
if (-not $tareasPath) { $tareasPath = Join-Path $raiz 'docs\tareas' }
$finalizadasPath = Join-Path $tareasPath 'finalizadas'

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

$abiertas = @(Get-ChildItem -LiteralPath $tareasPath -Filter '*.md' -File | Where-Object { $_.Name -match '^P\d+-\d+\.md$' } | Sort-Object { [int](($_.Name -split '-')[0].TrimStart('P')) }, { [int](($_.Name -split '-')[1] -replace '\.md$', '') })
$cerradas = @()
if (Test-Path -LiteralPath $finalizadasPath) {
	$cerradas = @(Get-ChildItem -LiteralPath $finalizadasPath -Filter '*.md' -File | Where-Object { $_.Name -match '^P\d+-\d+\.md$' } | Sort-Object { [int](($_.Name -split '-')[0].TrimStart('P')) }, { [int](($_.Name -split '-')[1] -replace '\.md$', '') })
}

if ($abiertas.Count -eq 0 -and $cerradas.Count -eq 0) {
	Write-Host "No hay tareas en $tareasPath. Nada que ejecutar."
	exit 0
}

$entradas = @()
foreach ($f in $abiertas) { $entradas += [pscustomobject]@{ Fichero = $f; Carpeta = 'abierta' } }
if ($Todas) {
	foreach ($f in $cerradas) { $entradas += [pscustomobject]@{ Fichero = $f; Carpeta = 'finalizada' } }
}

$filas = @()
foreach ($e in $entradas) {
	$f = $e.Fichero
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
		Punto   = $id
		Estado  = $estado
		Donde   = $donde
		Titulo  = $titulo
		Carpeta = $e.Carpeta
	}
}

$soloPendientes = @($filas | Where-Object { $_.Carpeta -eq 'abierta' -and $_.Estado -like '*pendiente*' })
$mostrar = @(if ($Pendientes) { $soloPendientes } else { $filas })

Write-Host ''
if ($mostrar.Count -eq 0) {
	Write-Host 'No hay tareas pendientes. Nada que ejecutar.' -ForegroundColor Green
}
else {
	foreach ($r in $mostrar) {
		if ($r.Carpeta -eq 'finalizada') {
			$marca = 'FINALIZADA'
			$color = 'DarkGray'
		}
		elseif ($r.Estado -like '*hecho*') {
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
	Write-Host ("Total: {0} tarea(s). Pendientes: {1}." -f $mostrar.Count, $soloPendientes.Count)
}

# La carpeta es el estado: si el plan y la carpeta no dicen lo mismo, una de las dos miente.
$sinArchivar = @($filas | Where-Object { $_.Carpeta -eq 'abierta' -and $_.Estado -like '*hecho*' })
if ($sinArchivar.Count -gt 0) {
	Write-Host ''
	Write-Host 'Ojo: el plan ya da por hechas estas tareas y siguen abiertas. Archívalas:' -ForegroundColor Yellow
	foreach ($h in $sinArchivar) {
		Write-Host ("  git mv docs\tareas\{0}.md docs\tareas\finalizadas\{0}.md" -f $h.Punto) -ForegroundColor Yellow
	}
}

$archivadasPendientes = @($filas | Where-Object { $_.Carpeta -eq 'finalizada' -and $_.Estado -like '*pendiente*' })
if ($archivadasPendientes.Count -gt 0) {
	Write-Host ''
	Write-Host 'Ojo: están archivadas y el plan las da por pendientes. O el plan o la carpeta:' -ForegroundColor Red
	foreach ($h in $archivadasPendientes) {
		Write-Host ("  {0}  (docs\tareas\finalizadas\{0}.md)" -f $h.Punto) -ForegroundColor Red
	}
}

$huerfanas = @($filas | Where-Object { $_.Estado -eq '(sin punto en el plan)' })
if ($huerfanas.Count -gt 0) {
	Write-Host ''
	Write-Host 'Ojo: hay tareas sin punto en el plan. O falta el punto, o sobra la tarea:' -ForegroundColor Red
	foreach ($h in $huerfanas) {
		if ($h.Carpeta -eq 'finalizada') { $ruta = "docs\tareas\finalizadas\$($h.Punto).md" }
		else { $ruta = "docs\tareas\$($h.Punto).md" }
		Write-Host ("  - {0} ({1})" -f $h.Punto, $ruta) -ForegroundColor Red
	}
}

if ($soloPendientes.Count -gt 0) {
	$siguiente = $soloPendientes[0]
	Write-Host ''
	Write-Host ("Siguiente: {0}  ->  docs\tareas\{0}.md" -f $siguiente.Punto) -ForegroundColor Cyan
}

exit 0
