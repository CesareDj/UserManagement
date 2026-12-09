<#
.SYNOPSIS
    Genera (o audita) el bloque del conjunto estricto de reglas de análisis en .editorconfig.

.DESCRIPTION
Lee las fuentes de verdad de las severidades y escribe el bloque delimitado por los marcadores
    ANALYSIS-SET:BEGIN y ANALYSIS-SET:END del .editorconfig, con una línea
    "dotnet_diagnostic.<ID>.severity = error" por cada regla del conjunto estricto.

Las fuentes son:
  - Reglas CA:  el globalconfig del SDK "analysislevel_8_all.globalconfig" (nivel 8).
  - Reglas IDE: el globalconfig del SDK "analysislevelstyle_all.globalconfig".
  - Reglas VSTHRD: los identificadores embebidos en el ensamblado del paquete
    "Microsoft.VisualStudio.Threading.Analyzers" (el paquete no distribuye globalconfig).
  - Reglas CS:   las tres fijadas a mano en el .editorconfig (CS0219, CS1998 y CS4014).

Solo entran las reglas que el SDK marca como "warning": las que el propio SDK deja en "none"
    (CA1514, CA1516, CA1871-CA1875, CA2022-CA2024, CA2262-CA2266) quedan fuera por decisión del SDK.

La herramienta no decide nada por su cuenta: el bloque congelado vive en el repositorio y esto
    sirve para regenerarlo o para auditar que sigue en consonancia con el SDK fijado en
    global.json.

.PARAMETER EditorConfigPath
    Ruta del .editorconfig. Por defecto, el de la raíz del repositorio.

.PARAMETER Check
    Solo comprueba: si el bloque generado no coincide con el del .editorconfig, lo avisa y devuelve
    el código de salida 1 sin escribir nada.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\generate-analysis-config.ps1 -Check
#>
[CmdletBinding()]
param(
    [string] $EditorConfigPath,
    [switch] $Check
)

$ErrorActionPreference = 'Stop'

$Raiz = Split-Path -Parent $PSScriptRoot
if (-not $EditorConfigPath) {
    $EditorConfigPath = Join-Path $Raiz '.editorconfig'
}

$MarcadorInicio = '# ANALYSIS-SET:BEGIN'
$MarcadorFin = '# ANALYSIS-SET:END'

function Get-VsthrdRuleIds {
    <#
    .SYNOPSIS
        Lee los identificadores VSTHRD del ensamblado del paquete de analizadores.
    .DESCRIPTION
        La versión sale de Directory.Packages.props; el valor de reserva es una copia del
        que declares ahí: si subes el paquete, actualiza también esta línea.
    #>
    param([string] $Raiz)

    $VersionAnalyzers = '18.12.1'
    $PaquetesProps = Join-Path $Raiz 'Directory.Packages.props'
    if (Test-Path $PaquetesProps) {
        $textoProps = [System.IO.File]::ReadAllText($PaquetesProps)
        if ($textoProps -match 'Microsoft\.VisualStudio\.Threading\.Analyzers"\s+Version="([^"]+)"') {
            $VersionAnalyzers = $matches[1]
        }
    }

    $EnsambladoAnalyzers = Join-Path $env:USERPROFILE ".nuget\packages\microsoft.visualstudio.threading.analyzers\$VersionAnalyzers\analyzers\cs\Microsoft.VisualStudio.Threading.Analyzers.dll"
    if (-not (Test-Path $EnsambladoAnalyzers)) {
        throw "No se encuentra el ensamblado del analizador de hilos $EnsambladoAnalyzers."
    }
    $bytes = [System.IO.File]::ReadAllBytes($EnsambladoAnalyzers)
    $texto = [System.Text.Encoding]::UTF8.GetString($bytes)
    $idsHilos = [regex]::Matches($texto, 'VSTHRD\d{3}') | ForEach-Object { $_.Value } | Sort-Object -Unique
    return $idsHilos
}

function Get-CompilerRuleIds {
    <#
    .SYNOPSIS
        Devuelve las reglas del compilador fijadas a mano.
    #>
    return @('CS0219', 'CS1998', 'CS4014')
}

$GlobalJson = Join-Path $Raiz 'global.json'
if (-not (Test-Path $GlobalJson)) {
    throw 'No se encuentra global.json: la versión del SDK la fija el proyecto.'
}
$ConfigSdk = (Get-Content -LiteralPath $GlobalJson -Raw | ConvertFrom-Json).sdk
if (-not $ConfigSdk.version) {
    throw 'global.json no fija una versión de SDK.'
}
$RollForward = if ($ConfigSdk.rollForward) { $ConfigSdk.rollForward } else { 'patch' }

$SdkVersiones = & dotnet --list-sdks
if ($LASTEXITCODE -ne 0 -or -not $SdkVersiones) {
    throw 'No se puede obtener la lista de SDK instalados con "dotnet --list-sdks".'
}
$VersionesInstaladas = @($SdkVersiones | ForEach-Object { $_.Split(' ')[0] })

function Select-SdkVersion {
    <#
    .SYNOPSIS
        Elige, entre los SDK instalados, el que compila el proyecto según global.json.
    .DESCRIPTION
        Resuelve la versión pedida respetando el rollForward de global.json: exacta con
        "disable", la más alta de la misma banda con "patch" y "latestPatch", la más alta
        del mismo mayor.menor con "feature" y "latestFeature", y la mayor instalada con
        "latestMajor".
    #>
    param([string] $Pedida, [string] $RollForward, [string[]] $Instaladas)

    $partes = $Pedida.Split('.')
    if ($partes.Count -lt 3) {
        throw "La versión de global.json ($Pedida) no tiene tres componentes."
    }
    $banda = [math]::Floor([int]$partes[2] / 100)

    if ($Instaladas -contains $Pedida) { return $Pedida }

    if ($RollForward -eq 'disable') {
        throw "El SDK $Pedida no está instalado y global.json fija rollForward=disable."
    }

    if ($RollForward -in 'patch', 'latestPatch') {
        $candidatas = @($Instaladas | Where-Object {
            $p = $_.Split('.')
            $p.Count -ge 3 -and $p[0] -eq $partes[0] -and $p[1] -eq $partes[1] -and
            ([math]::Floor([int]$p[2] / 100)) -eq $banda
        })
        if ($candidatas.Count -eq 0) {
            throw "No hay ningún SDK de la banda $partes[0].$partes[1].$($banda)xx instalado (global.json pide $Pedida)."
        }
        return ($candidatas | Sort-Object { [version]$_ } | Select-Object -Last 1)
    }

    if ($RollForward -in 'feature', 'latestFeature') {
        $candidatas = @($Instaladas | Where-Object {
            $p = $_.Split('.')
            $p.Count -ge 3 -and $p[0] -eq $partes[0] -and $p[1] -eq $partes[1]
        })
        if ($candidatas.Count -eq 0) {
            throw "No hay ningún SDK $partes[0].$partes[1].x instalado (global.json pide $Pedida)."
        }
        return ($candidatas | Sort-Object { [version]$_ } | Select-Object -Last 1)
    }

    if ($RollForward -eq 'latestMajor') {
        return ($Instaladas | Sort-Object { [version]$_ } | Select-Object -Last 1)
    }

    throw "rollForward no soportado por el script: $RollForward."
}

$VersionSdk = Select-SdkVersion -Pedida $ConfigSdk.version -RollForward $RollForward -Instaladas $VersionesInstaladas
$DirectorioSdk = Join-Path (Split-Path -Parent (Split-Path -Parent (Get-Command dotnet).Source)) "sdk\$VersionSdk"
if (-not (Test-Path $DirectorioSdk)) {
    $DirectorioSdk = Join-Path $env:ProgramFiles "dotnet\sdk\$VersionSdk"
}
if (-not (Test-Path $DirectorioSdk)) {
    throw "No se encuentra el directorio del SDK $VersionSdk."
}

$GlobalConfigCA = Join-Path $DirectorioSdk 'Sdks\Microsoft.NET.Sdk\analyzers\build\config\analysislevel_8_all.globalconfig'
$GlobalConfigIDE = Join-Path $DirectorioSdk 'Sdks\Microsoft.NET.Sdk\codestyle\cs\build\config\analysislevelstyle_all.globalconfig'

function Get-ReglasGlobalConfig {
    <#
    .SYNOPSIS
        Devuelve los identificadores de regla que el globalconfig indicado deja en "warning".
    #>
    param([string] $Ruta)

    if (-not (Test-Path $Ruta)) {
        throw "No se encuentra el globalconfig $Ruta."
    }

    $ids = New-Object 'System.Collections.Generic.List[string]'
    foreach ($linea in [System.IO.File]::ReadAllLines($Ruta)) {
        if ($linea -match '^dotnet_diagnostic\.(CA\d+|IDE\d+)\.severity\s*=\s*warning\s*$') {
            $ids.Add($matches[1])
        }
    }
    return $ids
}

function Get-BloqueMarcado {
    <#
    .SYNOPSIS
        Extrae el bloque delimitado por los marcadores; devuelve $null si no los encuentra.
    #>
    param([string] $Contenido)

    $inicio = $Contenido.IndexOf($MarcadorInicio)
    $fin = $Contenido.IndexOf($MarcadorFin)
    if ($inicio -lt 0 -or $fin -lt 0) { return $null }

    return $Contenido.Substring($inicio, ($fin + $MarcadorFin.Length) - $inicio)
}

function Get-RecuentoVigente {
    <#
    .SYNOPSIS
        Cuenta las reglas del conjunto estricto que hay ahora mismo en el .editorconfig.
    .DESCRIPTION
        Lee el bloque ANALYSIS-SET del .editorconfig y cuenta sus líneas
        "dotnet_diagnostic.<ID>.severity = error". Ese recuento es el conjunto vigente: el
        generado tiene que coincidir con él, y por eso no hace falta escribirlo a mano.
        Si el .editorconfig no está o no tiene el bloque, se devuelve 0 (no hay nada que
        comparar y el script no avisa).
    #>
    param([string] $Ruta)

    if (-not (Test-Path $Ruta)) { return 0 }

    $contenido = [System.IO.File]::ReadAllText($Ruta)
    $bloque = Get-BloqueMarcado -Contenido $contenido
    if ($null -eq $bloque) { return 0 }

    $lineas = $bloque -split "`r?`n" | Where-Object { $_ -match '^dotnet_diagnostic\..*\.severity\s*=\s*error\s*$' }

    return @($lineas).Count
}

$Reglas = New-Object 'System.Collections.Generic.List[string]'
foreach ($id in (Get-ReglasGlobalConfig -Ruta $GlobalConfigCA)) { $Reglas.Add($id) }
foreach ($id in (Get-ReglasGlobalConfig -Ruta $GlobalConfigIDE)) { $Reglas.Add($id) }

$idsHilos = Get-VsthrdRuleIds -Raiz $Raiz
foreach ($id in $idsHilos) { $Reglas.Add($id) }

foreach ($id in (Get-CompilerRuleIds)) { $Reglas.Add($id) }

$Ordenadas = $Reglas | Sort-Object -Unique
$Esperado = Get-RecuentoVigente -Ruta $EditorConfigPath
if ($Esperado -gt 0 -and $Ordenadas.Count -ne $Esperado) {
    Write-Warning "El conjunto estricto tiene $($Ordenadas.Count) reglas en vez de $Esperado (las que hay en el .editorconfig, SDK $VersionSdk)."
}

$lineas = New-Object 'System.Collections.Generic.List[string]'
$lineas.Add($MarcadorInicio)
$lineas.Add("# Conjunto estricto de reglas (P1-7): $($Ordenadas.Count) entradas a error.")
$lineas.Add("# Generado con tools\generate-analysis-config.ps1 a partir del SDK $VersionSdk.")
$lineas.Add("# No editar a mano: usa la herramienta (o su parámetro -Check para auditar).")
foreach ($id in $Ordenadas) {
    $lineas.Add("dotnet_diagnostic.$id.severity = error")
}
$lineas.Add($MarcadorFin)
$bloque = $lineas -join "`r`n"

if (-not (Test-Path $EditorConfigPath)) {
    throw "No se encuentra el .editorconfig $EditorConfigPath."
}

$contenido = [System.IO.File]::ReadAllText($EditorConfigPath)
$bloqueActual = Get-BloqueMarcado -Contenido $contenido
if ($null -eq $bloqueActual) {
    throw "El .editorconfig no tiene el bloque delimitado por $MarcadorInicio / $MarcadorFin."
}
$inicio = $contenido.IndexOf($bloqueActual, [System.StringComparison]::Ordinal)

$reglasEsperadas = ($Ordenadas | ForEach-Object { "dotnet_diagnostic.$_.severity = error" })
$reglasActuales = @(($bloqueActual -split "`r?`n") | Where-Object { $_ -match '^dotnet_diagnostic\.' })

if (($reglasEsperadas -join "`n") -eq ($reglasActuales -join "`n")) {
    Write-Host "El conjunto de reglas del .editorconfig está actualizado ($($Ordenadas.Count) reglas, SDK $VersionSdk)."
    exit 0
}

if ($Check) {
    Write-Host "El conjunto de reglas del .editorconfig NO coincide con el SDK $VersionSdk." -ForegroundColor Red
    $faltan = $reglasEsperadas | Where-Object { $reglasActuales -notcontains $_ }
    $sobran = $reglasActuales | Where-Object { $reglasEsperadas -notcontains $_ }
    if ($faltan) {
        Write-Host "  Faltan $($faltan.Count): $($faltan -join ', ')"
    }
    if ($sobran) {
        Write-Host "  Sobran $($sobran.Count): $($sobran -join ', ')"
    }
    exit 1
}

$nuevo = $contenido.Substring(0, $inicio) + $bloque + $contenido.Substring($inicio + $bloqueActual.Length)
$codificacion = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($EditorConfigPath, $nuevo, $codificacion)
Write-Host "Bloque del conjunto estricto regenerado: $($Ordenadas.Count) reglas (SDK $VersionSdk)."
