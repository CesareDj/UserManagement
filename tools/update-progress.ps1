<#
.SYNOPSIS
    Regenera el bloque de progreso de PLAN.md a partir de las tablas del apartado 1.

.DESCRIPTION
Lee las filas de las tablas de §1 del plan —las que enumera la lista $Partes—, calcula el avance
por peso (esfuerzo relativo) y por número de puntos, y reescribe el bloque delimitado por los
marcadores PROGRESS:BEGIN y PROGRESS:END. No toca ninguna otra parte del documento.

    Reglas de cálculo:
      - Un punto cuenta como completado cuando su columna «Estado» contiene «hecho».
      - Las filas descartadas (peso «—») no computan ni como punto ni como peso, pero se
        listan en el bloque para dejar constancia de la decisión del usuario.
      - Las barras se rellenan con el porcentaje truncado; los porcentajes se redondean a un
        decimal (con punto en la cabecera y las tablas, con coma en la prosa).

    Para añadir una iteración nueva basta con añadir una entrada a $Partes: el reconocimiento
    de las tablas, el recuento por iteración y la prosa del bloque se derivan de esa lista,
    así que no hay que tocar ningún otro sitio del script.

    Datos de las partes del plan: una entrada por iteración. La clave es el número de la tabla
    de §1 y el romano es el que aparece en la prosa del bloque de progreso.

    Cardinales en castellano para la prosa del bloque; a partir de veintiuno se usa el número.

.PARAMETER PlanPath
    Ruta del documento de plan. Por defecto, PLAN.md en la raíz del repositorio.

.PARAMETER Check
    Sólo comprueba: si el bloque generado no coincide con el del plan, lo avisa y devuelve
    el código de salida 1 sin escribir nada.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\update-progress.ps1 -Check
#>
[CmdletBinding()]
param(
    [string] $PlanPath,
    [switch] $Check
)

$ErrorActionPreference = 'Stop'

if (-not $PlanPath) {
    $PlanPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'PLAN.md'
}

$MarcadorInicio = '<!-- PROGRESS:BEGIN'
$MarcadorFin = '<!-- PROGRESS:END -->'
$AnchoBarraCabecera = 34
$AnchoBarraBloque = 20
$AnchoBarraTotal = 40
$AnchoTexto = 95
$Identificador = [System.Globalization.CultureInfo]::InvariantCulture

$Partes = @(
    [pscustomobject]@{ Clave = '1.1'; Romano = 'I' }
)

$PartesPorClave = @{}
foreach ($parte in $Partes) { $PartesPorClave[$parte.Clave] = $parte }

$Cardinales = @{
    1 = 'una'; 2 = 'dos'; 3 = 'tres'; 4 = 'cuatro'; 5 = 'cinco'; 6 = 'seis'; 7 = 'siete'
    8 = 'ocho'; 9 = 'nueve'; 10 = 'diez'; 11 = 'once'; 12 = 'doce'; 13 = 'trece'
    14 = 'catorce'; 15 = 'quince'; 16 = 'dieciséis'; 17 = 'diecisiete'; 18 = 'dieciocho'
    19 = 'diecinueve'; 20 = 'veinte'
}

function Format-Bar {
    <#
    .SYNOPSIS
        Dibuja una barra de progreso según el porcentaje indicado.
    #>
    param(
        [double] $Porcentaje,
        [int] $Ancho
    )

    $llenos = [math]::Floor($Porcentaje * $Ancho / 100.0)
    if ($llenos -lt 0) { $llenos = 0 }
    if ($llenos -gt $Ancho) { $llenos = $Ancho }

    return ('█' * $llenos) + ('░' * ($Ancho - $llenos))
}

function Format-Percent {
    <#
    .SYNOPSIS
        Formatea un porcentaje con punto decimal; el 100 % no lleva decimales.
    #>
    param([double] $Porcentaje)

    $valor = [math]::Round($Porcentaje, 1)
    if ($valor -ge 100) { return '100 %' }

    return $valor.ToString('0.0', $Identificador) + ' %'
}

function Format-PercentComa {
    <#
    .SYNOPSIS
        Formatea un porcentaje con coma decimal, como se escribe en la prosa.
    #>
    param([double] $Porcentaje)

    $valor = [math]::Round($Porcentaje, 1)
    return $valor.ToString('0.0', $Identificador).Replace('.', ',') + ' %'
}

function Get-Porcentaje {
    <#
    .SYNOPSIS
        Calcula el porcentaje de peso completado; un peso total de cero da cero.
    #>
    param(
        [double] $PesoHecho,
        [double] $PesoTotal
    )

    if ($PesoTotal -le 0) { return 0 }
    return ($PesoHecho * 100.0) / $PesoTotal
}

function Get-TextoTablas {
    <#
    .SYNOPSIS
        Describe el número de tablas del apartado 1 que alimentan el bloque de progreso.
    .DESCRIPTION
        Redacta «las diecisiete tablas de §1» a partir del número de iteraciones registradas en
        $Partes. Para una sola iteración el texto va en singular.
    #>
    param([int] $Cantidad)

    if ($Cantidad -eq 1) { return 'la tabla de §1' }

    $cardinal = $Cantidad.ToString()
    if ($Cardinales.ContainsKey($Cantidad)) { $cardinal = $Cardinales[$Cantidad] }

    return 'las ' + $cardinal + ' tablas de §1'
}

function Get-PlanRows {
    <#
    .SYNOPSIS
        Extrae las filas de las tablas del apartado 1 del plan.
    .DESCRIPTION
        Cada fila tiene la forma «| ID | Prioridad | Ítem | Riesgo | … | Peso | Estado | Commit |»;
        Peso, Estado y Commit van las tres últimas y antes caben columnas (p. ej. «Esfuerzo»).
        El bloque no es una columna: sale del prefijo del identificador («P1-7» → «P1»).
        Las filas descartadas (peso «—») se marcan con la marca de descarte.
    #>
    param([string] $Texto)

    $filas = New-Object System.Collections.Generic.List[object]
    $tabla = ''

    foreach ($linea in ($Texto -split "`n")) {
        $limpia = $linea.TrimEnd("`r")

        if ($limpia -match '^###\s+1\.(\d+)\b') {
            $clave = '1.' + $Matches[1]
            if ($PartesPorClave.ContainsKey($clave)) { $tabla = $clave; continue }
        }
        if ($limpia -match '^#{1,3}\s') { $tabla = ''; continue }
        if (-not $tabla) { continue }
        if (-not $limpia.StartsWith('|')) { continue }

        $celdas = $limpia.Split('|')
        if ($celdas.Count -lt 8) { continue }

        $id = $celdas[1].Trim()
        if ($id -notmatch '^P[0-9]+-[0-9]+b?$') { continue }

        $filas.Add([pscustomobject]@{
            Id = $id
            Parte = $tabla
            Bloque = ($id -split '-')[0]
            Peso = $celdas[$celdas.Count - 4].Trim()
            Estado = $celdas[$celdas.Count - 3].Trim()
        })
    }

    return $filas
}

function Get-WrappedLines {
    <#
    .SYNOPSIS
        Parte un texto en líneas de como mucho el ancho indicado.
    .DESCRIPTION
        Los tramos en negrita («**así**») no se parten y la puntuación final se queda
        pegada a la palabra o al tramo anterior.
    #>
    param(
        [string] $Texto,
        [int] $Ancho
    )

    $trozos = New-Object System.Collections.Generic.List[object]
    foreach ($coincidencia in [regex]::Matches($Texto, '\*\*[^*]+\*\*|\S+')) {
        $texto = $coincidencia.Value
        if ($texto -match '^[)\].,;:!?»]+$' -and $trozos.Count -gt 0) {
            $trozos[$trozos.Count - 1].Texto = $trozos[$trozos.Count - 1].Texto + $texto
            continue
        }

        $trozos.Add([pscustomobject]@{ Texto = $texto })
    }

    $lineas = New-Object System.Collections.Generic.List[string]
    $linea = ''

    foreach ($trozo in $trozos) {
        if ($linea.Length -eq 0) {
            $linea = $trozo.Texto
            continue
        }

        if (($linea.Length + 1 + $trozo.Texto.Length) -gt $Ancho) {
            $lineas.Add($linea)
            $linea = $trozo.Texto
            continue
        }

        $linea = $linea + ' ' + $trozo.Texto
    }

    if ($linea.Length -gt 0) { $lineas.Add($linea) }

    return $lineas
}

function Get-ProgressBlock {
    <#
    .SYNOPSIS
        Calcula el avance y devuelve el bloque de progreso completo, línea a línea.
    #>
    param([string] $Texto)

    $filas = Get-PlanRows -Texto $Texto

    $bloques = [ordered]@{}
    foreach ($nombre in @('P1')) {
        $bloques[$nombre] = [pscustomobject]@{
            Nombre = $nombre
            PesoTotal = 0
            PesoHecho = 0
            Puntos = 0
            PuntosHechos = 0
        }
    }

    $porParte = [ordered]@{}
    foreach ($parte in $Partes) {
        $porParte[$parte.Clave] = [pscustomobject]@{
            Nombre = $parte.Clave
            PesoTotal = 0
            PesoHecho = 0
            Puntos = 0
            PuntosHechos = 0
        }
    }

    $descartes = New-Object System.Collections.Generic.List[string]

    foreach ($fila in $filas) {
        $esDescartado = $fila.Peso -notmatch '^[0-9]+$'

        if ($fila.Estado -match 'descartado') { $esDescartado = $true }

        if ($esDescartado) {
            $descartes.Add($fila.Id)
            continue
        }

        $hecho = $fila.Estado -match 'hecho'
        $peso = [int] $fila.Peso

        $bloque = $bloques[$fila.Bloque]
        $bloque.PesoTotal += $peso
        $bloque.Puntos += 1
        if ($hecho) {
            $bloque.PesoHecho += $peso
            $bloque.PuntosHechos += 1
        }

        $parte = $porParte[$fila.Parte]
        $parte.PesoTotal += $peso
        $parte.Puntos += 1
        if ($hecho) {
            $parte.PesoHecho += $peso
            $parte.PuntosHechos += 1
        }
    }

    $pesoTotal = 0
    $pesoHecho = 0
    $puntosTotal = 0
    $puntosHechos = 0

    foreach ($bloque in $bloques.Values) {
        $pesoTotal += $bloque.PesoTotal
        $pesoHecho += $bloque.PesoHecho
        $puntosTotal += $bloque.Puntos
        $puntosHechos += $bloque.PuntosHechos
    }

    $porcentajeTotal = Get-Porcentaje -PesoHecho $pesoHecho -PesoTotal $pesoTotal
    $porcentajeTexto = Format-Percent -Porcentaje $porcentajeTotal

    $lineas = New-Object System.Collections.Generic.List[string]
    $lineas.Add('<!-- PROGRESS:BEGIN (generado por tools/update-progress.ps1 - no editar a mano) -->')
    $lineas.Add('')
    $lineas.Add('## Progreso')
    $lineas.Add('')
    $lineas.Add('```')
    $lineas.Add((Format-Bar -Porcentaje $porcentajeTotal -Ancho $AnchoBarraCabecera) + ' ' + $porcentajeTexto)
    $lineas.Add('```')
    $lineas.Add('')
    $lineas.Add('> **' + $porcentajeTexto + '** — ' + "$pesoHecho de $pesoTotal de peso ($puntosHechos de $puntosTotal puntos)")
    $lineas.Add('')
    $lineas.Add('| Bloque | Peso | Completado | Barra |')
    $lineas.Add('|---|---|---|---|')

    foreach ($bloque in $bloques.Values) {
        $porcentaje = Get-Porcentaje -PesoHecho $bloque.PesoHecho -PesoTotal $bloque.PesoTotal
        $lineas.Add(
            '| **' + $bloque.Nombre + '** | ' + $bloque.PesoTotal +
            ' | ' + $bloque.PesoHecho + ' de ' + $bloque.PesoTotal +
            ' (' + $bloque.PuntosHechos + '/' + $bloque.Puntos + ' puntos)' +
            ' | ' + (Format-Bar -Porcentaje $porcentaje -Ancho $AnchoBarraBloque) +
            ' ' + (Format-Percent -Porcentaje $porcentaje) + ' |')
    }

    $lineas.Add(
        '| **Total** | ' + $pesoTotal +
        ' | ' + $pesoHecho + ' de ' + $pesoTotal +
        ' (' + $puntosHechos + '/' + $puntosTotal + ' puntos)' +
        ' | ' + (Format-Bar -Porcentaje $porcentajeTotal -Ancho $AnchoBarraTotal) +
        ' **' + $porcentajeTexto + '** |')
    $lineas.Add('')

    $listaDescartes = ''
    if ($descartes.Count -eq 1) {
        $listaDescartes = $descartes[0]
    }
    elseif ($descartes.Count -gt 1) {
        $primeros = $descartes[0..($descartes.Count - 2)]
        $listaDescartes = ($primeros -join ', ') + ' y ' + $descartes[$descartes.Count - 1]
    }

    $resumenIteraciones = New-Object System.Collections.Generic.List[string]
    foreach ($parte in $Partes) {
        $datos = $porParte[$parte.Clave]
        $porcentaje = Get-Porcentaje -PesoHecho $datos.PesoHecho -PesoTotal $datos.PesoTotal
        $resumenIteraciones.Add(
            'Parte ' + $parte.Romano + ' **' + $datos.PesoHecho + ' de ' + $datos.PesoTotal +
            ' (' + (Format-PercentComa -Porcentaje $porcentaje) + ')** — ' +
            $datos.PuntosHechos + ' de ' + $datos.Puntos + ' puntos')
    }

    if ($descartes.Count -gt 0) {
        $fraseDescartes = '**Descartes (decisión del usuario):** el plan recoge **sólo mejoras de código**, sin ' +
            'cambiar el comportamiento de la aplicación. Quedan fuera: ' + $listaDescartes + '. ' +
            'Su peso no computa, así que el porcentaje mide el trabajo que queda por hacer. '
    }
    else {
        $fraseDescartes = '**Alcance (decisión del usuario):** el plan recoge **sólo mejoras de código**, sin ' +
            'cambiar el comportamiento de la aplicación, así que el porcentaje mide el trabajo que queda por hacer. '
    }

    $prosa = 'El avance se mide por **peso** (esfuerzo relativo), no por número de puntos. ' +
        'Fuente de verdad: ' + (Get-TextoTablas -Cantidad $Partes.Count) +
        ' (columnas **Peso** y **Estado**). ' +
        $fraseDescartes +
        '**Por iteración:** ' + ($resumenIteraciones -join '; ') + '.'

    foreach ($linea in (Get-WrappedLines -Texto $prosa -Ancho $AnchoTexto)) {
        $lineas.Add('> ' + $linea)
    }

    $lineas.Add('')
    $lineas.Add('<!-- PROGRESS:END -->')

    return $lineas
}

if (-not (Test-Path -LiteralPath $PlanPath)) {
    Write-Error ('No se encuentra el plan en ' + $PlanPath + '.')
    exit 2
}

$contenido = [System.IO.File]::ReadAllText($PlanPath)
$contenido = $contenido.Replace("`r`n", "`n")

$lineasPlan = $contenido -split "`n"

$indiceInicio = -1
$indiceFin = -1
for ($i = 0; $i -lt $lineasPlan.Count; $i++) {
    if ($lineasPlan[$i].StartsWith($MarcadorInicio)) { $indiceInicio = $i }
    if ($lineasPlan[$i].StartsWith($MarcadorFin)) { $indiceFin = $i }
}

if ($indiceInicio -lt 0 -or $indiceFin -lt $indiceInicio) {
    Write-Error 'No se encuentra el bloque PROGRESS en el plan.'
    exit 2
}

$bloqueNuevo = Get-ProgressBlock -Texto $contenido
$bloqueActual = $lineasPlan[$indiceInicio..$indiceFin]

$iguales = ($bloqueActual.Count -eq $bloqueNuevo.Count)
if ($iguales) {
    for ($i = 0; $i -lt $bloqueActual.Count; $i++) {
        if ($bloqueActual[$i] -ne $bloqueNuevo[$i]) { $iguales = $false; break }
    }
}

if ($iguales) {
    Write-Host 'El bloque de progreso ya está al día.'
    exit 0
}

if ($Check) {
    Write-Host 'El bloque de progreso del plan NO coincide con el generado:'
    Write-Host ''
    $bloqueNuevo | ForEach-Object { Write-Host $_ }
    exit 1
}

$nuevas = New-Object System.Collections.Generic.List[string]
for ($i = 0; $i -lt $indiceInicio; $i++) { $nuevas.Add($lineasPlan[$i]) }
foreach ($linea in $bloqueNuevo) { $nuevas.Add($linea) }
for ($i = $indiceFin + 1; $i -lt $lineasPlan.Count; $i++) { $nuevas.Add($lineasPlan[$i]) }

$resultado = ($nuevas -join "`r`n")
[System.IO.File]::WriteAllText($PlanPath, $resultado, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ('Bloque de progreso regenerado en ' + $PlanPath)
exit 0
