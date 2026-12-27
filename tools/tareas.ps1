<#
.SYNOPSIS
	Lista las subtareas de la tarea abierta, cruzadas con la tabla de su plan.

.DESCRIPTION
	Cada tarea tiene su plan en docs\tareas\Plan_<TAREA>.md y sus subtareas en docs\tareas\<TAREA>_nn.md,
	así que el plan y la ficha se encuentran solos: la fila de la tabla dice qué toca y el nombre del
	fichero dice dónde está. No hay índice que mantener.

	Este script recorre los planes abiertos, lee su tabla de subtareas y saca una línea por ficha,
	diciendo cuál es la siguiente que toca ejecutar.

	La carpeta es el estado. Una subtarea abierta está en docs\tareas\ y se puede ejecutar; una
	cerrada está en docs\tareas\finalizadas\ y no se ejecuta nunca: se conserva como registro del
	cambio. Por eso, por defecto, sólo se listan las abiertas.

	No modifica nada: sólo lee e informa.

.PARAMETER tareasPath
	Carpeta de las tareas. Por defecto, docs\tareas en la raíz del repositorio.

.PARAMETER Pendientes
	Sólo las subtareas abiertas que el plan no da todavía por hechas.

.PARAMETER Todas
	Lista también las de docs\tareas\finalizadas\. Sin este modificador sólo salen las abiertas, que
	son las únicas que se pueden ejecutar.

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
	[switch] $Pendientes,
	[switch] $Todas
)

$ErrorActionPreference = 'Stop'

$raiz = Split-Path -Parent $PSScriptRoot
if (-not $tareasPath) { $tareasPath = Join-Path $raiz 'docs\tareas' }
$finalizadasPath = Join-Path $tareasPath 'finalizadas'

if (-not (Test-Path -LiteralPath $tareasPath)) {
	Write-Host "No hay carpeta de tareas ($tareasPath). Nada que ejecutar."
	exit 0
}

$planes = @(Get-ChildItem -LiteralPath $tareasPath -Filter 'Plan_*.md' -File | Sort-Object Name)

if ($planes.Count -eq 0) {
	Write-Host ''
	Write-Host 'No hay ninguna tarea abierta: falta el plan (docs\tareas\Plan_<TAREA>.md).' -ForegroundColor Yellow
	Write-Host 'La rama la abre el analista, con orden del usuario; el plan y las subtareas también los escribe él.'
	exit 0
}

# Estado de cada subtarea según la tabla de su plan. La primera aparición manda.
$estados = @{}
$titulos = @{}
foreach ($plan in $planes) {
	foreach ($linea in [System.IO.File]::ReadAllLines($plan.FullName)) {
		if ($linea -notmatch '^\|\s*([A-Za-z0-9]+(?:_[A-Za-z0-9]+)*_\d+)\s*\|') { continue }
		$campos = $linea.Split('|')
		if ($campos.Count -lt 6) { continue }
		$id = $campos[1].Trim()
		if ($estados.ContainsKey($id)) { continue }
		$estados[$id] = $campos[4].Trim()
		$titulos[$id] = $campos[2].Trim()
	}
}

$abiertas = @(Get-ChildItem -LiteralPath $tareasPath -Filter '*.md' -File |
	Where-Object { $_.Name -match '^[A-Za-z0-9]+(?:_[A-Za-z0-9]+)*_\d+\.md$' -and $_.Name -notlike 'Plan_*' } |
	Sort-Object Name)

$cerradas = @()
if (Test-Path -LiteralPath $finalizadasPath) {
	$cerradas = @(Get-ChildItem -LiteralPath $finalizadasPath -Filter '*.md' -File |
		Where-Object { $_.Name -match '^[A-Za-z0-9]+(?:_[A-Za-z0-9]+)*_\d+\.md$' -and $_.Name -notlike 'Plan_*' } |
		Sort-Object Name)
}

if ($abiertas.Count -eq 0 -and $cerradas.Count -eq 0) {
	Write-Host ''
	Write-Host "No hay subtareas en $tareasPath. Nada que ejecutar."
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

	$titulo = ''
	if ($titulos.ContainsKey($id)) { $titulo = $titulos[$id] }
	if (-not $titulo) {
		foreach ($l in [System.IO.File]::ReadAllLines($f.FullName)) {
			if ($l -match '^#\s+(.+)$') { $titulo = $Matches[1].Trim(); break }
		}
		if ($titulo.StartsWith($id)) {
			$titulo = $titulo.Substring($id.Length).TrimStart([char[]]@(' ', ':', '-', [char]0x2014, [char]0x2013))
		}
	}

	$donde = ''
	foreach ($l in [System.IO.File]::ReadAllLines($f.FullName)) {
		if ($l -match '^\*\*Dónde\*\*:\s*(.+)$') {
			$valor = $Matches[1]
			if ($valor -match '`([^`]+)`') { $donde = $Matches[1] } else { $donde = $valor.Trim() }
			break
		}
	}

	if ($estados.ContainsKey($id)) { $estado = $estados[$id] } else { $estado = '(sin fila en el plan)' }

	$filas += [pscustomobject]@{
		Subtarea = $id
		Estado   = $estado
		Donde    = $donde
		Titulo   = $titulo
		Carpeta  = $e.Carpeta
	}
}

$soloPendientes = @($filas | Where-Object { $_.Carpeta -eq 'abierta' -and $_.Estado -notlike '*hecha*' })
$mostrar = @(if ($Pendientes) { $soloPendientes } else { $filas })

Write-Host ''
if ($mostrar.Count -eq 0) {
	Write-Host 'No hay subtareas pendientes. Nada que ejecutar.' -ForegroundColor Green
}
else {
	foreach ($r in $mostrar) {
		if ($r.Carpeta -eq 'finalizada') {
			$marca = 'FINALIZADA'
			$color = 'DarkGray'
		}
		elseif ($r.Estado -like '*hecha*') {
			$marca = 'hecha     '
			$color = 'DarkGray'
		}
		elseif ($r.Estado -like '*sin fila*') {
			$marca = 'sin plan  '
			$color = 'Red'
		}
		else {
			$marca = 'PENDIENTE '
			$color = 'Yellow'
		}
		Write-Host ("  [{0}] {1}  {2}" -f $marca, $r.Subtarea, $r.Titulo) -ForegroundColor $color
		if ($r.Donde) { Write-Host ("               {0}" -f $r.Donde) -ForegroundColor DarkGray }
	}

	Write-Host ''
	Write-Host ("Total: {0} subtarea(s). Pendientes: {1}." -f $mostrar.Count, $soloPendientes.Count)
}

# La carpeta es el estado: si el plan y la carpeta no dicen lo mismo, una de las dos miente.
$sinArchivar = @($filas | Where-Object { $_.Carpeta -eq 'abierta' -and $_.Estado -like '*hecha*' })
if ($sinArchivar.Count -gt 0) {
	Write-Host ''
	Write-Host 'Ojo: el plan ya da por hechas estas subtareas y siguen abiertas. Archívalas:' -ForegroundColor Yellow
	foreach ($h in $sinArchivar) {
		Write-Host ("  Move-Item docs\tareas\{0}.md docs\tareas\finalizadas\" -f $h.Subtarea) -ForegroundColor Yellow
	}
}

$archivadasPendientes = @($filas | Where-Object { $_.Carpeta -eq 'finalizada' -and $_.Estado -notlike '*hecha*' })
if ($archivadasPendientes.Count -gt 0) {
	Write-Host ''
	Write-Host 'Ojo: están archivadas y el plan no las da por hechas. O el plan o la carpeta:' -ForegroundColor Red
	foreach ($h in $archivadasPendientes) {
		Write-Host ("  {0}  (docs\tareas\finalizadas\{0}.md)" -f $h.Subtarea) -ForegroundColor Red
	}
}

$huerfanas = @($filas | Where-Object { $_.Estado -eq '(sin fila en el plan)' })
if ($huerfanas.Count -gt 0) {
	Write-Host ''
	Write-Host 'Ojo: hay subtareas sin fila en el plan. O falta la fila, o sobra la ficha:' -ForegroundColor Red
	foreach ($h in $huerfanas) {
		if ($h.Carpeta -eq 'finalizada') { $ruta = "docs\tareas\finalizadas\$($h.Subtarea).md" }
		else { $ruta = "docs\tareas\$($h.Subtarea).md" }
		Write-Host ("  - {0} ({1})" -f $h.Subtarea, $ruta) -ForegroundColor Red
	}
}

if ($soloPendientes.Count -gt 0) {
	$siguiente = $soloPendientes[0]
	Write-Host ''
	Write-Host ("Siguiente: {0}  ->  docs\tareas\{0}.md" -f $siguiente.Subtarea) -ForegroundColor Cyan
}

exit 0
