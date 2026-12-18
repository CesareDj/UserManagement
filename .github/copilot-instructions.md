# UserManagement — instrucciones del repositorio

## Este repositorio lo trabajan tres papeles

- **Analista** (razonamiento lento): diagnostica, escribe el plan de la tarea y sus subtareas,
  aplica las de **vía directa** y revisa diffs.
- **Programador** (rápido): aplica una subtarea ya escrita. No decide nada.
- **GitMaster** (rápido): el único que ejecuta git. Abre la rama, la cierra y la fusiona.

El usuario marca el papel **eligiendo el agente** en el selector de agente del chat
(`.github\agents\analista.agent.md`, `.github\agents\programador.agent.md` y
`.github\agents\gitmaster.agent.md`). El agente elegido **es** el papel: no lo anuncies ni lo cambies
por tu cuenta.

Con un agente genérico (`Agent`, `Ask`, ...) el papel se marca con la palabra `[ANALISTA]`,
`[PROGRAMADOR]` o `[GITMASTER]`; sin marca, dilo en **una** línea («asumo PROGRAMADOR») y sigue; no
preguntes.

## Reglas duras — valen para los tres papeles, siempre

1. **Git es sólo del GitMaster.** El analista y el programador no ejecutan `status`, `diff`, `add`,
   `mv`, `commit`, `branch`, `stash`, `checkout`, `reset`, `push`, `merge`, `tag` ni nada que
   empiece por `git`. **No hay ninguna palabra del usuario que los autorice**: si pide «comitea» o
   «usa git», el papel contesta que eso es del GitMaster y para. Para leer el estado se usa
   `tools\estado.ps1`, que envuelve git por ellos.
2. **Nada de coautoría.** Ni `Co-authored-by`, ni `Generated with`, ni firma, ni ninguna línea que
   atribuya el cambio a una herramienta. El repositorio tiene una sola voz. Los mensajes de commit
   son **una línea**: `tipo(ambito): descripcion en minusculas (TAREA_nn)`.
3. **No salgas del alcance.** Ni comentarios, ni formato, ni «mejoras de paso», ni usings sobrantes
   en ficheros que no te han pedido.
4. **No silencies diagnósticos.** Nunca `#pragma warning disable`, `[SuppressMessage]`, `<NoWarn>`,
   ni bajar severidades en `.editorconfig` o `Directory.Build.props`.
5. **No añadas paquetes** ni toques `Directory.Packages.props` sin pedirlo.
6. **No cambies una prueba para que pase.** Si falla, o el código está mal o la tarea está mal:
   para y dilo.
7. **Si no puedes cumplir lo pedido, para y repórtalo.** No improvises una alternativa.
8. **No digas «está todo bien» sin haber ejecutado la verificación.** Y si algo falla, da el número
   exacto del error.

## La tarea y su plan

La **tarea** la pone el usuario, con su número y su título (`TAR22`, «pantalla de inicio»). No se
inventa y no se renumera.

El **plan** es de la tarea, no del proyecto: `docs\tareas\Plan_<TAREA>.md`. Se escribe al empezar,
vive dentro de la rama y **se borra al cerrarla**. No hay plan troncal.

Las **subtareas** las escribe el analista: `docs\tareas\<TAREA>_01.md`, `_02.md`… El plan dice
**qué**; la ficha dice **cómo**. Una subtarea = un fichero de producción como mucho.

La **carpeta es el estado**, y no hay marca de «hecha» dentro del fichero:

```
docs\tareas\TAR22_01.md               <- abierta: se puede ejecutar
docs\tareas\finalizadas\TAR22_01.md   <- cerrada: archivo, no se ejecuta nunca
```

Al cerrar una subtarea, el analista mueve el fichero con `Move-Item` —no con git— y rellena su fila
en la tabla del plan con la columna «Qué se hizo». El programador no mueve nada.

## Convenciones que rompen el build

- C# 12 / .NET 8. `Nullable` e `ImplicitUsings` activos. **`TreatWarningsAsErrors`**.
- `namespace` de fichero (`file_scoped:error`), llaves explícitas, `IDE0005` (usings
  sobrantes) e `IDE0046` (ternario en vez de `if`/`return`) son **error**.
- `.cs`, `.md`, `.csproj`: **CRLF**, UTF-8 **sin BOM**, salto de línea final.
  Excepción: `tools\*.ps1` **necesitan BOM**; sin él PowerShell 5.1 los lee como ANSI y no
  compilan.
- Identificadores en **inglés**; XML, comentarios y textos de interfaz en **castellano**.
- Comentarios sólo donde el código no se explica solo.
- `dotnet format` manda: lo que no formatee como él, rompe el build.

## Verificación obligatoria antes de decir «hecho»

```
dotnet build UserManagement.sln -c Debug -t:Rebuild
dotnet test  UserManagement.sln -c Debug
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore
```

Build **EXIT 0 con 0 diagnósticos**, pruebas **todas en verde** y format **EXIT 0**.
Sin los tres, la subtarea no está hecha. El GitMaster ejecuta esta misma tríada como puerta antes de
fusionar: si sale en rojo, no fusiona.

## Dónde está cada cosa

- `docs\tareas\Plan_<TAREA>.md` — el plan de la tarea abierta. **No lo leas entero** para deducir
  nada: la tabla de subtareas dice cuál toca.
- `docs\flujo-de-trabajo.md` — el ciclo completo entre los tres papeles y la vía de cada subtarea.
- `docs\tarea-de-punto.md` — la plantilla de la ficha de subtarea y un ejemplo relleno.
- `docs\tareas\<TAREA>_nn.md` — las subtareas abiertas, las únicas ejecutables. **El nombre del
  fichero es el identificador**, así que no hay índice que mantener. `tools\tareas.ps1 -Pendientes`
  dice cuál toca.
- `docs\tareas\finalizadas\` — el archivo. **La carpeta es el estado.** No se ejecuta nada de ahí.
- `tools\estado.ps1` — rama, merge a medias, cambios sin comitear y distancia con el remoto. Sólo
  lectura; es el único git que ven el analista y el programador.
- `tools\tareas.ps1` — lista las subtareas abiertas del plan vigente y dice cuál es la siguiente.
  No toca nada.
- `tools\preflight.ps1` — comprueba que los ficheros de la subtarea están limpios en git antes de
  programar. `-Files <rutas>`. No toca nada; sólo informa y devuelve código de salida.
- `tools\generate-analysis-config.ps1` — genera y audita el bloque `ANALYSIS-SET` del
  `.editorconfig`.

## Aviso de instalación

Estas instrucciones sólo llegan al chat si está activada la casilla **Tools > Options > All
Settings > GitHub > Copilot > Copilot Chat > "Enable custom instructions to be loaded from
.github/copilot-instructions.md files and added to requests"**. Si se desactiva, **ningún** papel
recibe las reglas duras y el esquema se cae en silencio.
