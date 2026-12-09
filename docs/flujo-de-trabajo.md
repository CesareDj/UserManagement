# Flujo de trabajo con dos modelos

UserManagement se mantiene con dos modelos de Copilot en la misma conversación de Visual Studio:
uno **lento y con más razonamiento** (analiza, decide, revisa, actualiza el plan y prepara el
commit) y otro **rápido** (escribe el código). El papel se elige con el **selector de agente** del
chat (`Analista` o `Programador`) y el modelo con el **selector de modelo**; no hace falta cambiar
de conversación.

## Glosario, antes de seguir

| Palabra | Qué es |
|---|---|
| **Analista** | el modelo lento. Decide, escribe la tarea, revisa el diff, cierra el plan |
| **Ejecutor** | el modelo rápido. Escribe el código que dice la tarea |
| **Tarea** | la nota que escribe el analista con el cambio exacto: fichero, método, código de antes y de después. Plantilla en `docs\tarea-de-punto.md` |
| **Ficheros de la tarea** | los que la tarea nombra en su línea «Ficheros a tocar». Normalmente uno |
| **Preflight** | la comprobación previa: ¿esos ficheros están limpios en git? |
| **Árbol limpio** | `git status` no muestra ningún cambio pendiente |
| **Vía** | cómo se aplica un punto: **tarea** (la ejecuta el rápido) o **directa** (la aplica el analista). Ver más abajo |

## El problema real: el traspaso

Lo que se pierde al cambiar de modelo no es la velocidad, es el **contexto**. El modelo rápido
no recuerda lo que razonó el lento: solo ve lo que queda escrito en el hilo, y el hilo se
recorta cuando la conversación crece.

Por eso el traspaso no puede ser una explicación en prosa. Tiene que ser un **artefacto**: la
tarea de punto (`docs\tarea-de-punto.md`). Si la tarea está escrita, el ejecutor no necesita
entender el porqué; si no está escrita, el ejecutor improvisa y hay que deshacerlo.

## Las cuatro ruedas: agente, modelo, modo y permisos

Cada turno se ajustan **cuatro** selectores, no uno: el **agente** elige el papel, el **modelo**
elige *quién* responde, el **modo** elige *cuánto aguanta* antes de devolver el turno y los
**permisos** eligen *qué puede ejecutar sin preguntar*.

| Agente | Papel | Fichero |
|---|---|---|
| **Analista** | el que decide y escribe la tarea | `.github\agents\analista.agent.md` |
| **Programador** | el ejecutor: escribe el código de la tarea | `.github\agents\programador.agent.md` |
| **Agent** | genérico de Visual Studio, con todas las herramientas | — |
| **Ask** | genérico de Visual Studio, sin herramientas | — |
| **Debugger**, **Profiler**, **CppIndex**, **Modernize**, **MSBuild**, **Test** | integrados de Visual Studio o de extensiones; no son de este flujo | — |

El selector de agente de Visual Studio 2026 (18.12) lista **exactamente** los diez de
«Personalización de IA > Agentes». `Plan` **no está**: la documentación de Microsoft lo describe
como una entrada de ese selector, pero la extensión instalada no trae ninguna descripción de ese
agente —sólo restos del chat anterior, como el mensaje «Error al abrir el archivo del plan»—. Así
que a día de hoy todo lo que hay en ese selector es un agente, y ninguno produce el plan del
repo: `PLAN.md` lo escribe el analista.

El agente **no** fija modelo a propósito: usa el que esté elegido en el selector, y así el mismo
papel se puede probar con modelos distintos sin tocar ficheros. El frontmatter admite un campo
`model:` para atarlo, pero aquí no se usa: los identificadores de modelo cambian con cada
actualización de Copilot y un agente clavado a un modelo retirado deja de arrancar.

El **modo** y los **permisos** son dos selectores distintos y también independientes:

| Selector | Valor | Qué hace |
|---|---|---|
| Modo | **Interactivo** | Contesta y espera al siguiente mensaje |
| Modo | **Autopilot** | Encadena pasos hasta que él considera que ha terminado |
| Permisos | **Manual** | Pide confirmación antes de ejecutar una herramienta |
| Permisos | **Permitir todo** (`Allow all`) | Ejecuta sin preguntar |

Combinación correcta:

- agente **Analista** + modelo lento + **Interactivo** + **Permitir todo**
- agente **Programador** + modelo rápido + **Interactivo** + **Permitir todo**

**`Permitir todo` no cambia lo que el agente sabe hacer, sólo si te avisa antes.** No da
capacidades nuevas, no cambia el razonamiento, no cambia cuándo termina el turno —eso es el modo—
y no cambia el modelo. Es un interruptor de «no me interrumpas», y por eso puede quedarse fijo en
los dos papeles. `Manual` sigue siendo una opción legítima para el analista si quieres verlo pasar
en cada escritura de `PLAN.md`, pero no es necesaria: la tarea y el `git diff` son la red, no el
diálogo de aprobación.

`Autopilot` está prohibido aquí para los dos papeles: encadena cambios sin parar y se salta el «si
algo no encaja, para y reporta». El ejecutor no necesita `Autopilot` para ir rápido —eso lo dan el
modelo y la tarea, que ya dice exactamente qué hacer—, y sí necesita parar en cuanto algo no cuadre.

**`Autopilot` + `Manual` es la peor pareja**: las herramientas que no estén aprobadas de antemano se
**rechazan** en vez de preguntar, así que el turno se corta a medias sin decir por qué. Si alguna
vez se prueba `Autopilot`, va con `Permitir todo`, y nunca en este repo.

**Los permisos no son una barrera, son un aviso.** La regla «git sólo con permiso explícito» vive
en `.github\copilot-instructions.md`, es texto, y el selector de permisos no la conoce: con
`Permitir todo`, si el agente decide que toca un `git commit`, no pregunta. Lo que protege de
verdad es lo de siempre —árbol limpio antes, `git diff` después y una tarea que diga el cambio
exacto—. Lo que más avisos genera es el terminal, y el ejecutor lo necesita para `dotnet build` y
`dotnet test`, así que ahí no se puede recortar.

El modo y los permisos se guardan **por sesión** y se pueden fijar por defecto en **Configurar
valores predeterminados** (menú del modo) → ajustes de Chat. **No se pueden declarar en el
`.agent.md`**: un agente no decide su propia libertad, y por eso esta tabla no se puede convertir
en ficheros. Lo único que un agente sí puede acotar desde su frontmatter es la lista de `tools:`, y
ésa sí es una protección permanente: al analista se le pueden dejar sólo las herramientas de
lectura y escritura que necesita, y entonces da igual cómo esté el permiso.

**Con `Permitir todo` no hay red.** Antes de pasarle la tarea al ejecutor, deja el árbol limpio
(`git status`) o commitea lo anterior. Así, si la tarea estaba mal, `git diff` lo enseña y
`git checkout -- .` lo deshace sin drama.

## Reparto de papeles

| Tarea | Modelo | Por qué |
|---|---|---|
| Decidir *si* hay que cambiar algo | lento | es juicio, no ejecución |
| Elegir entre dos diseños | lento | requiere sopesar el repo entero |
| Decidir la **vía** del punto | lento | es juicio: depende de si el cambio puede romper algo |
| Escribir la tarea | lento | es el contrato (vía tarea) o la ficha del cambio (vía directa) |
| Escribir el código de un punto de vía **tarea** | rápido | mecánico si la tarea está bien |
| Escribir el código de un punto de vía **directa** | lento | no hay bucle que ahorrar; la ficha se escribe después |
| Ejecutar build / test / format | rápido; el analista en vía directa | mecánico |
| Revisar el diff resultante | lento | es juicio otra vez |
| Marcar el punto en `PLAN.md` | lento | el plan es del usuario |
| Regenerar la barra de progreso | rápido o lento | `tools\update-progress.ps1` |
| `git commit` | lento, **con permiso** | el permiso es personal de cada conversación |

## La vía: ¿tarea o directa?

La vía no decide **si** hay tarea —todo punto lleva la suya— sino **quién la ejecuta y cuándo
nace**. Una tarea contiene el diff literal, así que escribirla cuesta lo mismo que el cambio: lo
que se ahorra con la vía directa es el **bucle de verificación**, no el documento.

| Vía | Cuándo | Quién la aplica | Dónde nace su tarea |
|---|---|---|---|
| **directa** | el cambio no puede romper la compilación ni la suite: una línea, un `??`, envolver una llamada en `Task.Run`. Sin tipos nuevos, sin firmas, sin `.resx`, sin pruebas | el analista, al cerrar el barrido | ya en `docs\tareas\finalizadas\`, con el diff aplicado |
| **tarea** | el cambio puede romper algo y habrá que iterar sobre errores: tipos nuevos, métodos reordenados, firmas, recursos, pruebas | el ejecutor | en `docs\tareas\`, y se archiva al cerrarla |

La pregunta no es «¿sé hacerlo?» —siempre se sabe— sino «¿voy a tener que pelearme con el
compilador?». Si la respuesta es que no, el analista aplica el cambio y escribe la ficha después.

**La vía se decide al confirmar el hallazgo, no al terminar la tarea.** No hace falta esperar al
final del análisis: en el momento en que el defecto está confirmado ya se conoce la forma del
arreglo. Si no se conoce, no es un hallazgo, es una sospecha, y las sospechas se descartan, no se
escriben. Así que la vía se decide a la vez que el peso, con el mismo dato delante.

Cuatro reglas que la sostienen:

1. **La tarea de un punto de vía directa nace cerrada.** Se escribe cuando el cambio ya está
   aplicado y verificado, y va directa a `docs\tareas\finalizadas\`. Nunca al nivel superior: un
   fichero abierto es una orden, y esa orden no es del ejecutor.
2. **Se aplica al final del barrido, nunca durante.** Si el analista toca código mientras sigue
   revisando, el resto del análisis se hace sobre otro árbol. Primero se revisa el área entera y
   se decide la vía de cada hallazgo; después se aplican los directos de una vez y se verifica
   una sola vez.
3. **La vía se escribe en el plan**, en el detalle del punto (`§XXXN.1`), en la línea de riesgo,
   peso y ficheros. Así el ejecutor ve de un vistazo qué puntos no son suyos.
4. **La carpeta es el estado.** Al cerrar un punto de vía tarea, `git mv` del fichero a
   `docs\tareas\finalizadas\`. No hay ninguna marca de «hecha» dentro de la tarea, y el ejecutor
   no ve lo que está archivado.

Un cambio sin punto en el plan es un cambio sin rastro: la vía directa **sólo se aplica si en ese
mismo mensaje hay permiso para escribir `PLAN.md`**. Si el usuario sólo pidió «busca cosas», el
analista las propone con su vía y espera.

Lo que **no** cambia con esto: el analista sigue sin escribir código a mitad de un barrido, sigue
sin decidir solo y sigue sin commitear. La vía directa no es «el analista programa»; es «el
analista se ahorra pedir su propio trabajo».

## El ciclo, paso a paso

1. **Agente `Analista`** (modelo lento). Se le da el punto del plan, el síntoma o un barrido. Lee
   lo que haga falta, razona y, por cada hallazgo que confirma, decide **peso y vía** en el mismo
   momento. Un hallazgo sin vía no está terminado.
2. **Cierre de los puntos de vía directa**, si los hay. El analista los aplica de una vez —nunca a
   mitad del barrido—, corre la verificación una sola vez, los marca en `PLAN.md` y escribe su
   tarea ya archivada en `docs\tareas\finalizadas\`: es la ficha del cambio, no una orden.
3. **Guardar la tarea** de los puntos de vía **tarea**: `docs\tareas\P1-nnn.md`. **El nombre del
   fichero es el identificador del punto**, así que el plan y la tarea se encuentran solos, sin
   índice. Si el hilo se recorta, la tarea sobrevive en disco. Cuando el punto se cierra,
   `git mv` a `docs\tareas\finalizadas\`.
4. **Preflight antes de programar.** `tools\preflight.ps1 -Files <los de la tarea>` comprueba
   que esos ficheros están limpios en git. Si dice `[ALTO]`, `git stash push -u -- <fichero>`
   (o commitear, con permiso). El motivo no es la limpieza por la limpieza: es que **el diff
   que aparezca después sea todo del ejecutor**. Con cambios previos mezclados no se puede
   revisar ni deshacer sin arrastrarlos.
5. **Agente `Programador`** (modelo rápido). No hace falta decirle cuál: ejecuta
   `tools\tareas.ps1 -Pendientes`, que lista las tareas de `docs\tareas\` cruzadas con el estado
   del plan, y coge la primera. Aplica esa, verifica y pega la salida. **Una tarea, una tanda**:
   las demás son otro turno. Si prefieres ser explícito, pega la ruta de la tarea en el mensaje
   y nada más.
6. **Revisar la salida**. Si el ejecutor reportó un desajuste, se vuelve al paso 1 con ese dato.
7. **Agente `Analista` sobre el diff** (modelo lento). Revisar el diff, no el repo entero: el repo
   ya está revisado; lo nuevo es el diff.
8. **Cierre** (modelo lento): marcar el punto en `PLAN.md`, regenerar la barra, dejar el commit
   **preparado** —`git status --short`, `git diff --stat` y el mensaje exacto— y esperar. El
   commit se hace cuando el usuario escribe «comitea», ni antes ni por iniciativa propia.

## El informe de cierre: dos cestos, siempre

Al terminar un barrido, el analista no suelta un párrafo largo ni una lista de veinte líneas. Da
**dos cestos y nada más**, porque son las dos únicas preguntas que el usuario necesita responder:

1. **Lo que encontré y apliqué.** Una línea por punto, con el identificador y el fichero. Ya está
   hecho y verificado; no hay nada que decidir.
2. **Lo que encontré y dejo al programador.** Una línea por punto, con el identificador y la ruta
   de su tarea. Esto es lo que se le pasa al ejecutor cuando se comitee.

Debajo, el estado del árbol y el mensaje de commit preparado. Nada de explicar el razonamiento
otra vez: el razonamiento está en el plan, en la sección de la iteración.

Si un cesto está vacío, se dice «nada» y no se rellena. Un informe con un solo cesto es una
señal legítima —todo era de vía directa, o todo era de vía tarea—, no un error.

## El plan no es una tarea

Es el error más caro y el más fácil de cometer. El plan dice **qué** y **por qué**; la tarea
dice **cómo**, con el código literal de antes y de después.

Si al ejecutor se le dice «he metido puntos nuevos en el plan, ejecútalos», tiene que deducir
el código del plan, y saldrá una versión distinta de la acordada. Por eso el agente
`.github\agents\programador.agent.md` le prohíbe deducir tareas y le manda pedirla.

Consecuencia práctica: **cada punto necesita su tarea**. Los de vía tarea, antes de programarse, en
`docs\tareas\P1-nnn.md`; los de vía directa, después de aplicarse, en
`docs\tareas\finalizadas\P1-nnn.md`. Si el analista añade varios puntos de golpe, escribe todas sus
tareas y luego se van pasando de una en una.

Y la consecuencia para el usuario, que es la que de verdad ahorra ruido: **el plan es cosa de dos,
el analista y él**. Al ejecutor no se le habla del plan; se le habla de tareas. No necesita saber
qué punto hay detrás ni cuál es su identificador: le basta con «ejecuta las tareas pendientes».
Meter el plan en esa conversación sólo abre la puerta a que deduzca el código.

## Cómo encuentra el ejecutor su tarea

Sin que el usuario tenga que decir cuál: **el nombre del fichero es el identificador**. El punto
`P1-324` del plan tiene su tarea en `docs\tareas\P1-324.md`.

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
```

Saca una línea por tarea con su estado —`PENDIENTE`, `hecha`, `FINALIZADA` o `sin plan`—, avisa de
las incoherencias (una abierta cuyo punto ya está hecho, una archivada cuyo punto sigue pendiente, o
una tarea sin punto en el plan) y termina con
`Siguiente: P1-nnn  ->  docs\tareas\P1-nnn.md`. El ejecutor abre ese fichero y para. El usuario
no tiene que leer nada ni elegir nada.

Sin modificador sólo salen las **abiertas**: lo que está en `finalizadas\` no se lista y no se
ejecuta. `-Todas` las añade, para revisarlas o volcarlas a JIRA.

**Y no tiene que recordar ningún identificador.** Cualquiera de estas frases es la misma orden:
«ejecuta las tareas pendientes», «ejecuta las tareas que te he puesto», «revisa el plan y ejecuta
las tareas», «haz lo siguiente». Las cuatro acaban en `tools\tareas.ps1 -Pendientes` y en la
primera tarea de la lista. «Revisa el plan» **no** autoriza a deducir el código del plan: el plan
sólo se consulta para saber si el punto ya está hecho. Si el usuario no sabe qué tareas hay, es lo
normal —para eso está la herramienta—, no un dato que le falte.

## Lo que no se le pide al analista

«Busca cambios que implementar» es la peor petición posible: sin un objetivo concreto, el
analista tiene que justificar la revisión y acaba inventando hallazgos de relleno. Funciona
mucho mejor apuntar a algo:

- «revisa `LanguageController` por concurrencia»
- «¿puede `X` lanzar antes de que `Y` esté listo?»
- «este test falla a veces, mira por qué»
- «este punto del plan, ¿sigue teniendo sentido?»

## Reglas de convivencia

- **Una tarea, un turno.** Si en el mismo turno del ejecutor se cuelan otras peticiones, el
  ejecutor hereda el razonamiento del analista y se distrae. La tarea va al final y sola.
- **El ejecutor no deduce tareas.** Si no se la pegan, la pide. Deducirla de `PLAN.md` es la
  forma más rápida de que implemente una versión distinta de la acordada.
- **El analista no implementa puntos de vía tarea.** Si empieza a escribir el código de una tarea,
  se pierde la ventaja: eso lo escribe el rápido. La única excepción son los puntos de **vía
  directa**, que cierra él, al final del barrido y de una sola vez.
- **Nada se cierra sin tarea.** Un punto cerrado deja su fichero en `docs\tareas\finalizadas\`, sea
  cual sea la vía. Si no está, el punto no está cerrado, por mucho que el plan diga «hecho».
- **Nada de "está todo bien" sin pegar la salida.** Vale para los dos modelos.
- **El permiso de commit no se hereda.** Ni entre turnos ni entre modelos. La única palabra que
  autoriza es «comitea», y vale sólo para el turno en que se escribe: «hazlo», «adelante»,
  «tienes tareas para hacer» o que se acabe el turno no son permiso. Si un mensaje se puede leer
  como encargo o como permiso, es encargo.

## Lo que nunca se delega

- Decidir *si* un cambio merece la pena.
- Elegir entre dos diseños posibles.
- Interpretar «esto está mal».
- Dar un punto del plan por cerrado.
- Escribir en `PLAN.md`.
- Commitear.

## Frases que evitan el 80 % de los problemas

- «Si no hay nada real, dilo y para.» — corta la invención de hallazgos de relleno.
- «¿Este cambio puede romper la compilación? Si no, lo aplicas tú y escribes la ficha al cerrar.»
  — decide la vía sin darle vueltas.
- «Pega la salida real de la verificación.» — corta el "hecho" sin comprobar.
- «Toca solo los ficheros de la tarea.» — corta el reformateo accidental.
- «Si algo no encaja, para y repórtalo con la línea exacta.» — corta la improvisación.

## Lo que este flujo no hace

Estas decisiones se toman una vez y no se vuelven a discutir cada vez que aparece una herramienta
nueva que propone lo contrario. Lo que sigue no es una lista de deseos: es lo que ya se hace, y
por qué.

**Cómo se revisa y cómo se corrige:**

- **Por radio de daño, no por orden de fichero.** Primero lo que puede corromper datos o perder
  ficheros, después la concurrencia y el hilo de UI, después los recursos y los procesos, después
  las pruebas, y el estilo al final.
- **Los atajos de las pruebas se vetan**, aunque el build esté verde: una prueba desactivada, una
  aserción vaciada o un `catch` mudo convierten «no cambies una prueba para que pase» en algo
  comprobable. Se reporta y se para.
- **El bucle de corrección está acotado.** Si el número de errores no baja en tres intentos, se
  para y se pega el estado. Un bucle que no progresa es el síntoma de que la tarea está mal.
- **Antipatrones concretos**, no consejos genéricos: reloj inyectable en vez de `DateTime.Now`,
  nada de sincronizar sobre `async`, `async void` sólo en manejadores de evento.
- **La versión manda.** Se escribe con el C# que admite el `LangVersion` del proyecto, y la lista
  de qué se puede usar está en los dos agentes. No se sube la versión para que compile una sintaxis
  nueva: eso es un punto del plan con su propia tarea.
- **La lista se recorta al proyecto.** Una regla que nunca puede dispararse sólo enseña a ignorar
  la lista, así que los antipatrones de lo que el proyecto no tiene no entran.

**Y lo que directamente no se hace:**

- **Plan en prosa por tarea.** Al ejecutor se le da el cómo, no el qué. Un plan escrito para que
  otro lo interprete acaba en una versión distinta de la acordada.
- **Commit por tarea.** El commit lo autoriza el usuario, punto por punto, y el permiso no se
  hereda entre turnos. El árbol sucio es el estado normal; el commit es la excepción.
- **Un tercer papel de QA.** El QA lo hace el usuario; añadir un agente sólo reparte la
  responsabilidad sin quitarle trabajo a nadie.
- **Automatismos que se ejecutan solos** —hooks, servidores de herramientas, pasos que descargan
  paquetes. En Visual Studio no hay dónde engancharlos, y lo que hacían lo hace la revisión del
  diff. Un servidor de navegación de código por Roslyn queda como opción pendiente de permiso, no
  como parte del flujo.
- **Stack que el proyecto no tiene.** Las convenciones se escriben para el código que hay, no para
  el que tendría otro proyecto.

## Requisito de instalación

Visual Studio solo inyecta `.github\copilot-instructions.md` si está activada la casilla
**Tools > Options > All Settings > GitHub > Copilot > Copilot Chat > "Enable custom
instructions to be loaded from .github/copilot-instructions.md files and added to requests"**.
Sin esa casilla, las reglas duras no llegan y el flujo vuelve a depender de la memoria.

Los dos agentes viven en `.github\agents\` y el chat nuevo los lista en el **selector de agente**
en cuanto se abren el repo o la solución; no hay nada que registrar. Si no aparece el selector de
agente, es que sigue activo el chat anterior: se cambia con la casilla **Use new Copilot chat
experience** (mismas opciones) y reiniciando Visual Studio.

El **Administrador de agentes** (selector de agente > «Administrador de agentes», o
**Personalización de IA > Agentes**) sirve para **ver, editar y crear** agentes, no para
lanzarlos: ahí `Analista` y `Programador` salen con origen «Personalizado (área de trabajo)», que
es la señal de que Visual Studio los ha leído del repo. El agente se **elige** en el selector del
chat, y el modelo se sigue eligiendo aparte, con su propio selector.
