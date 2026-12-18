# UserManagement — instrucciones del repositorio

## Dos papeles

- **Analista** (lento): diagnostica, escribe el plan y las subtareas, aplica las de **vía directa**,
  revisa diffs y mueve git **sólo cuando se lo ordenan**.
- **Programador** (rápido): aplica una subtarea ya escrita. No decide nada y no toca git.

El papel lo marca el **agente elegido** en el selector (`.github\agents\analista.agent.md`,
`programador.agent.md`). El agente elegido **es** el papel: no lo anuncies ni lo cambies por tu
cuenta.

Con un agente genérico (`Agent`, `Ask`...) el papel se marca con `[ANALISTA]` o `[PROGRAMADOR]`; sin
marca, di en **una** línea «asumo PROGRAMADOR» y sigue; no preguntes.

## Reglas duras — los dos, siempre

1. **Git es sagrado.** El **programador** no lo toca nunca. El **analista**, sólo con una orden
explícita del usuario en ese turno: **«comenzamos»**, **«terminamos»** o **«comitea»**. La orden no
se hereda de un turno anterior ni se deduce de «hazlo» o «ya está todo». Para **mirar** el estado
está `tools\estado.ps1`, que no necesita permiso.
   - Nunca `push --force`, ni `git add -A` / `git add .` / `git commit -a`, ni `git branch -D`, ni
     comitear en `develop`, ni tocar `master`. Rutas exactas, sacadas del plan.
   - Si el árbol tiene ficheros que no están en el plan, se para y se pregunta.
   - Un comando por llamada, nunca encadenados con `;`.
2. **Nada de coautoría.** Ni `Co-authored-by`, ni `Generated with`, ni firma. Una sola voz. Los
   mensajes son **una línea**: `tipo(ambito): descripcion en minusculas (TAREA_nn)`.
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

La **tarea** la pone el usuario con su número y título (`TAR22`, «pantalla de inicio»). No se
inventa ni se renumera.

El **plan** es de la tarea: `docs\tareas\Plan_<TAREA>.md`. Se escribe al empezar, vive en la rama y
**se borra al cerrarla**. No hay plan troncal.

Las **subtareas** las escribe el analista: `docs\tareas\<TAREA>_01.md`, `_02.md`… El plan dice
**qué**; la ficha dice **cómo**. Una subtarea = un fichero de producción como mucho.

La **carpeta es el estado**, y no hay marca de «hecha» dentro del fichero:

```
docs\tareas\TAR22_01.md               <- abierta: se puede ejecutar
docs\tareas\finalizadas\TAR22_01.md   <- cerrada: archivo, no se ejecuta nunca
```

Al cerrar, el analista mueve el fichero con `Move-Item` —no con git— y rellena su fila del plan.
El programador no mueve nada.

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

Build **EXIT 0 con 0 diagnósticos**, pruebas **en verde**, format **EXIT 0**. Sin los tres, no está
hecho. El analista ejecuta la misma tríada como puerta antes de fusionar.

## Dónde está cada cosa

- `docs\tareas\Plan_<TAREA>.md` — el plan de la tarea abierta. No lo leas entero: la tabla dice
  cuál toca.
- `docs\flujo-de-trabajo.md` — el ciclo entre papeles y la vía de cada subtarea.
- `docs\tarea-de-punto.md` — plantilla de ficha y ejemplo relleno.
- `docs\tareas\<TAREA>_nn.md` — subtareas abiertas, las únicas ejecutables. El nombre del fichero
  **es** el identificador. `tools\tareas.ps1 -Pendientes` dice cuál toca.
- `docs\tareas\finalizadas\` — el archivo. **La carpeta es el estado.** No se ejecuta nada de ahí.
- `tools\estado.ps1` — rama, merge a medias, cambios y distancia al remoto. Sólo lectura; es el
  único git que necesita el programador.
- `tools\tareas.ps1` — subtareas abiertas del plan vigente y cuál es la siguiente. No toca nada.
- `tools\preflight.ps1` — ¿esos ficheros están limpios en git? `-Files <rutas>`. No toca nada.
- `tools\generate-analysis-config.ps1` — genera y audita el bloque `ANALYSIS-SET` del
  `.editorconfig`.
- `docs\kit\LEEME.md` — los ficheros del kit, cómo llevarlo a otro proyecto y las lecciones que
  costaron un atasco. Se lee una vez; no es de uso diario.

## Aviso de instalación

Estas instrucciones sólo llegan al chat si está activada la casilla **Tools > Options > All
Settings > GitHub > Copilot > Copilot Chat > "Enable custom instructions to be loaded from
.github/copilot-instructions.md files and added to requests"**. Si se desactiva, **ningún** papel
recibe las reglas duras y el esquema se cae en silencio.
