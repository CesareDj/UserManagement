# 01_Seguridad_10 — Que `tools\tareas.ps1` reconozca tareas con guion bajo

**Qué**: que el listado de subtareas encuentre los ficheros de una tarea cuyo identificador lleva
guion bajo, y que la ficha del kit explique cómo se cruzan plan y carpeta.
**Por qué**: con la tarea llamada `01_Seguridad`, `tools\tareas.ps1` respondía «No hay subtareas en
docs\tareas. Nada que ejecutar» habiendo siete fichas abiertas. El script exigía un identificador de
tarea sin guiones bajos y la tabla del plan con el identificador suelto, así que la herramienta
mentía en el único momento en que se la necesita.
**Dónde**: `tools\tareas.ps1`, líneas 71 y 80-88; `docs\tarea-de-punto.md`, sección «Dónde van y cómo
se llaman».
**Toca**: 2 ficheros: el script y la ficha del kit que describe la convención que el script aplica.
**Riesgo**: bajo. El script es de sólo lectura y no entra en la solución.
**Deshacer**: `git checkout -- tools\tareas.ps1 docs\tarea-de-punto.md` (lo ejecuta el analista, con orden)

## El cambio

La expresión regular del nombre de fichero pasa de `^[A-Za-z0-9]+_\d+\.md$` a admitir grupos
separados por guion bajo, y se excluye `Plan_*` de forma explícita: sin esa exclusión, un plan
llamado `Plan_01.md` se colaría como subtarea.

La misma expresión, aplicada a las filas de la tabla, exige ahora el identificador completo
(`01_Seguridad_01`), que es lo que la tabla ya escribe. La columna `Estado` sigue en la cuarta
posición, así que la tabla del plan mantiene el orden `# | Título | Qué se hizo | Estado` y la vía va
al final.

`tools\tareas.ps1` es un `.ps1`: **necesita BOM**. Al editarlo se pierde, y sin él PowerShell 5.1 lo
lee como ANSI y los acentos rompen el script. Se vuelve a añadir después de guardar.

## Código

Antes:

```powershell
		if ($linea -notmatch '^\|\s*([A-Za-z0-9]+_\d+)\s*\|') { continue }
```

Después:

```powershell
		if ($linea -notmatch '^\|\s*([A-Za-z0-9]+(?:_[A-Za-z0-9]+)*_\d+)\s*\|') { continue }
```

Antes:

```powershell
$abiertas = @(Get-ChildItem -LiteralPath $tareasPath -Filter '*.md' -File |
	Where-Object { $_.Name -match '^[A-Za-z0-9]+_\d+\.md$' } |
	Sort-Object Name)

$cerradas = @()
if (Test-Path -LiteralPath $finalizadasPath) {
	$cerradas = @(Get-ChildItem -LiteralPath $finalizadasPath -Filter '*.md' -File |
		Where-Object { $_.Name -match '^[A-Za-z0-9]+_\d+\.md$' } |
		Sort-Object Name)
}
```

Después:

```powershell
$abiertas = @(Get-ChildItem -LiteralPath $tareasPath -Filter '*.md' -File |
	Where-Object { $_.Name -match '^[A-Za-z0-9]+(?:_[A-Za-z0-9]+)*_\d+\.md$' -and $_.Name -notlike 'Plan_*' } |
	Sort-Object Name)

$cerradas = @()
if (Test-Path -LiteralPath $finalizadasPath) {
	$cerradas = @(Get-ChildItem -LiteralPath $finalizadasPath -Filter '*.md' -File |
		Where-Object { $_.Name -match '^[A-Za-z0-9]+(?:_[A-Za-z0-9]+)*_\d+\.md$' -and $_.Name -notlike 'Plan_*' } |
		Sort-Object Name)
}
```

En `docs\tarea-de-punto.md` se añade, tras el párrafo «Sin carpetas por tarea»:

```markdown
El identificador de tarea admite guiones bajos —`01_Seguridad` da `01_Seguridad_01.md`— y la columna
`#` de la tabla del plan lleva el identificador **completo**, no el número suelto: es lo que
`tools\tareas.ps1` cruza con el nombre del fichero.
```

## Verificación

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1
	-> lista las 6 subtareas abiertas, «Pendientes: 6», sin avisos de «sin fila en el plan»
```

El BOM del script se comprueba así, y debe dar `True`:

```powershell
$b = [System.IO.File]::ReadAllBytes('tools\tareas.ps1')
($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)
```
