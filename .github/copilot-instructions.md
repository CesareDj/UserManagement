# UserManagement — instrucciones del repositorio

## Este repositorio lo trabajan dos modelos

- **Analista** (razonamiento lento): diagnostica, decide, escribe tareas, aplica los puntos de
  **vía directa** y revisa diffs.
- **Ejecutor** (rápido): aplica tareas ya escritas. No decide nada.

El usuario marca el papel **eligiendo el agente** `Analista` o `Programador` en el selector de
agente del chat (`.github\agents\analista.agent.md` y `.github\agents\programador.agent.md`). El
agente elegido **es** el papel: si pone `Analista`, eres el analista; si pone `Programador`, el
ejecutor. No lo anuncies ni lo cambies por tu cuenta.

Con un agente genérico (`Agent`, `Ask`, ...) el papel se marca con la palabra `[ANALISTA]` /
`[PROGRAMADOR]`; sin marca, dilo en **una** línea («asumo PROGRAMADOR») y sigue; no preguntes.

## La vía de un punto: `tarea` o `directa`

Una tarea contiene el diff literal, así que cuesta lo mismo que el cambio. La vía no decide **si**
hay tarea —todo punto lleva la suya— sino **quién la ejecuta y cuándo nace**.

- **`directa`** — el cambio no puede romper la compilación ni la suite (una línea, un `??`,
  envolver una llamada en `Task.Run`; sin tipos nuevos, sin firmas, sin `.resx`, sin pruebas).
  Lo aplica el analista, y su ficha **nace ya archivada** en `docs\tareas\finalizadas\`.
- **`tarea`** — el cambio puede romper algo y habrá que iterar sobre errores. Lo aplica el
  ejecutor: su tarea nace en `docs\tareas\` y se archiva al cerrarla.

La decide el analista al confirmar el hallazgo, a la vez que el peso, y se escribe en el detalle
del punto (`§XXXN.1`). Los puntos de vía directa se aplican **al final del barrido, nunca
durante**, y se cierran en ese mismo turno. **La carpeta es el estado**: cerrada = en
`finalizadas\`, sin ninguna marca dentro del fichero. Detalle en `docs\flujo-de-trabajo.md`.

## Reglas duras — valen para los dos papeles, siempre

1. **Git, sólo con permiso explícito del usuario en esta conversación.** Ni commit, ni push,
   ni ramas, ni tags, ni `reset`, ni `stash`, ni `add`. Un permiso de otro turno u otra
   conversación no se hereda. **La única palabra que autoriza es «comitea»**, y vale sólo para el
   turno en que se escribe: «hazlo», «adelante», «tienes tareas para hacer» o que se acabe el
   turno **no** son permiso. Si dudas, no toques git. Al cerrar un punto, deja el commit
   **preparado** —`git status --short`, `git diff --stat` y el mensaje exacto— y espera.
   Ojo a la diferencia: «tienes tareas» **no** autoriza git, pero **sí** es la orden de ejecutar
   las tareas pendientes. Se ejecuta y se deja el árbol sucio, sin comitear.
2. **`PLAN.md` es de sólo lectura para el programador.** No lo edites, no lo reformatees, no
   marques puntos, no añadas partes. Sólo el analista lo toca, y **pedir una revisión ya es
   permiso para registrar**: «revisa el código», «mira a ver si hay algo que mejorar» o «haz un
   barrido» autorizan a escribir puntos nuevos con su parte entera y su orden de ejecución. Lo
   que no autorizan es tocar código; los puntos de **vía directa** que salgan de una revisión se
   aplican cuando el usuario diga «aplícalos» o «arréglalo». Un barrido que no deja rastro en el
   plan es un barrido que no se hizo. Detalle en `.github\agents\analista.agent.md`.
3. **No salgas del alcance.** Ni comentarios, ni formato, ni «mejoras de paso», ni usings
   sobrantes en ficheros que no te han pedido.
4. **No silencies diagnósticos.** Nunca `#pragma warning disable`, `[SuppressMessage]`,
   `<NoWarn>`, ni bajar severidades en `.editorconfig` o `Directory.Build.props`.
5. **No añadas paquetes** ni toques `Directory.Packages.props` sin pedirlo.
6. **No cambies una prueba para que pase.** Si falla, o el código está mal o la tarea está
   mal: para y dilo.
7. **Si no puedes cumplir lo pedido, para y repórtalo.** No improvises una alternativa.
8. **No digas «está todo bien» sin haber ejecutado la verificación.** Y si algo falla, da el
   número exacto del error.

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
Sin los tres, el punto no está hecho.

## Dónde está cada cosa

- `PLAN.md` — largo. **No lo leas entero.** Busca el identificador (`P1-nnn`) y lee
  sólo su `§XXXN.1`; el orden de ejecución está en `§8.N`.
- `docs\flujo-de-trabajo.md` — el bucle completo entre los dos modelos y la vía de cada punto.
- `docs\tarea-de-punto.md` — la plantilla de tarea, cuándo hace falta y un ejemplo relleno.
- `docs\tareas\P1-nnn.md` — las tareas abiertas, las únicas ejecutables. **El nombre del fichero
  es el identificador del punto**, así que no hay índice que mantener. `tools\tareas.ps1
  -Pendientes` dice cuál toca.
- `docs\tareas\finalizadas\P1-nnn.md` — el archivo: tareas cerradas y fichas de los puntos de vía
  directa. **La carpeta es el estado**, no hay marca de «hecha» dentro. No se ejecuta nada de ahí;
  se mueve con `git mv` al cerrar el punto, para no perder el historial.
- `.github\instructions\plan.instructions.md` — convenciones de `PLAN.md`. Se adjunta sola
  cuando el plan entra en contexto; no hace falta leerla.
- `tools\update-progress.ps1` — regenera la barra de progreso; `-Check` verifica sin escribir.
- `tools\tareas.ps1` — lista las tareas abiertas de `docs\tareas\` cruzadas con el estado de
  `PLAN.md`, marca las huérfanas y las incoherencias entre carpeta y plan, y dice cuál es la
  siguiente. `-Pendientes` filtra; `-Todas` añade las de `finalizadas\`. No toca nada.
- `tools\preflight.ps1` — comprueba que los ficheros de la tarea están limpios en git antes de
  programar. `-Files <rutas>`. No toca nada; sólo informa y devuelve código de salida.
- `README.md` — arquitectura. Si añades un fichero de producción, va también ahí.
