<#
.SYNOPSIS
	Comprueba que el árbol de trabajo está listo antes de pasarle una tarea al ejecutor.

.DESCRIPTION
	El objetivo no es tener el árbol limpio por limpieza: es que el diff que aparezca después
	sea todo del ejecutor. Si hay cambios a medias mezclados, el resultado no se puede revisar
	ni deshacer sin arrastrarlos.

	El script lee `git status --porcelain` y compara con la lista de ficheros que la tarea va a
	tocar. Sólo bloquea si alguno de esos ficheros ya viene sucio; lo que la tarea no toca da
	igual y se lista aparte, como aviso.

	No toca nada: ni stash, ni commit, ni reset. Sólo informa y devuelve código de salida.

.PARAMETER Files
	Ficheros que la tarea va a tocar, tal como aparecen en ella. Si se omite, cualquier cambio
	pendiente bloquea.

.PARAMETER Quiet
	Sólo el veredicto, sin el resumen del repositorio.

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\preflight.ps1 -Files Forms\Main\LanguageController.cs

.EXAMPLE
	powershell -NoProfile -ExecutionPolicy Bypass -File tools\preflight.ps1
#>
[CmdletBinding()]
param(
	[string[]] $Files,
	[switch] $Quiet
)

$ErrorActionPreference = 'Stop'

function Get-RutaRelativa {
	param([string] $Ruta)
	$limpia = $Ruta.Trim()
	if ($limpia.StartsWith('"') -and $limpia.EndsWith('"')) {
		$limpia = $limpia.Substring(1, $limpia.Length - 2)
	}
	$limpia = $limpia.Replace('\', '/')
	while ($limpia.StartsWith('./')) { $limpia = $limpia.Substring(2) }
	return $limpia
}

$raiz = (& git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($raiz)) {
	Write-Host '[ERROR] No es un repositorio git.' -ForegroundColor Red
	exit 2
}
$raiz = $raiz.Trim()

$rama = (& git -C $raiz rev-parse --abbrev-ref HEAD 2>$null)
$ultimo = (& git -C $raiz log -1 --oneline 2>$null)

$lineas = @(& git -C $raiz status --porcelain=v1 --untracked-files=all 2>$null)
if ($LASTEXITCODE -ne 0) {
	Write-Host '[ERROR] git status falló.' -ForegroundColor Red
	exit 2
}

$sucios = New-Object System.Collections.Generic.List[string]
foreach ($linea in $lineas) {
	if ([string]::IsNullOrWhiteSpace($linea)) { continue }
	if ($linea.Length -lt 4) { continue }
	$ruta = $linea.Substring(3)
	if ($ruta.Contains(' -> ')) {
		$ruta = ($ruta -split ' -> ')[-1]
	}
	$sucios.Add((Get-RutaRelativa -Ruta $ruta))
}

if (-not $Quiet) {
	Write-Host ''
	Write-Host "Repositorio : $($raiz.Replace('/', '\'))"
	Write-Host "Rama        : $rama"
	Write-Host "Último      : $ultimo"
}

if ($Files) {
	$objetivo = @($Files | ForEach-Object { Get-RutaRelativa -Ruta $_ })
	$choque = @($objetivo | Where-Object { $sucios -contains $_ })
	$ajenos = @($sucios | Where-Object { $objetivo -notcontains $_ })

	if (-not $Quiet) {
		Write-Host "A tocar     : $($objetivo.Count) fichero(s)"
	}

	if ($choque.Count -gt 0) {
		Write-Host ''
		Write-Host '[ALTO] No empieces todavía: estos ficheros ya tienen cambios sin guardar en git:' -ForegroundColor Red
		foreach ($c in $choque) { Write-Host "  - $c" -ForegroundColor Red }
		Write-Host ''
		Write-Host 'Si empiezas así, al terminar no se podrá separar lo que cambie el ejecutor de lo'
		Write-Host 'que ya habías cambiado tú, y deshacer uno borraría el otro.'
		Write-Host 'Qué hacer antes de programar (una de las dos):'
		foreach ($c in $choque) {
			Write-Host "  git stash push -u -- `"$c`""
		}
		Write-Host '  (o commitear esos cambios, con permiso del usuario)'
		exit 1
	}

	if (-not $Quiet) {
		if ($ajenos.Count -gt 0) {
			Write-Host ''
			Write-Host "Aviso: hay $($ajenos.Count) cambio(s) sin guardar en ficheros que la tarea no toca. Dan igual:" -ForegroundColor Yellow
			foreach ($a in $ajenos) { Write-Host "  · $a" -ForegroundColor DarkGray }
		}
		Write-Host ''
	}

	Write-Host '[OK] Esos ficheros están limpios. Todo lo que cambie a partir de ahora es del ejecutor.' -ForegroundColor Green
	exit 0
}

if ($sucios.Count -gt 0) {
	Write-Host ''
	Write-Host "[ALTO] Hay $($sucios.Count) cambio(s) sin guardar y no has dicho qué ficheros va a tocar la tarea:" -ForegroundColor Red
	foreach ($s in $sucios) { Write-Host "  - $s" -ForegroundColor Red }
	Write-Host ''
	Write-Host 'Pasa -Files con los ficheros que la tarea manda tocar, o deja el árbol limpio antes.'
	exit 1
}

Write-Host ''
Write-Host '[OK] Árbol limpio. Todo lo que cambie a partir de ahora es del ejecutor.' -ForegroundColor Green
exit 0
