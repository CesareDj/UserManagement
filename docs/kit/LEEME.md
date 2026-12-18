# El kit de dos papeles

Qué es, qué ficheros lo componen y cómo se lleva a otro proyecto.

**Versión del kit:** 3 — 18 de diciembre de 2026.

## Qué es

Un esquema para que un asistente escriba código sin desmadrarse: **dos papeles**, un plan por tarea y
**git en manos de uno solo y sólo con una orden**. No depende del lenguaje: nació en una API .NET y
se lleva igual a cualquier repositorio con ramas.

La idea que lo sostiene todo: **el que decide que algo está bien no es el que lo escribe**. El
analista decide y revisa; el programador ejecuta una ficha sin criterio propio. Que el analista
también mueva git no rompe esa separación: la refuerza, porque git deja de ser un papel y pasa a ser
una puerta que sólo abre una orden explícita del usuario.

Estos documentos están escritos para que una IA los lea rápido: frases cortas, tablas y listas. Si
alguno crece, se condensa antes de añadirle nada.

## Los ficheros

| Fichero | Qué hace | Al traspasar |
|---|---|---|
| `.github\copilot-instructions.md` | las reglas duras, para los dos papeles | personalizar la tríada |
| `.github\agents\analista.agent.md` | decide, escribe el plan y las subtareas y mueve git con orden | personalizar la tríada |
| `.github\agents\programador.agent.md` | aplica una subtarea al pie de la letra | personalizar la tríada |
| `docs\flujo-de-trabajo.md` | el ciclo completo entre papeles | personalizar la tríada |
| `docs\tarea-de-punto.md` | plantilla de subtarea y ejemplo relleno | rehacer el ejemplo |
| `docs\tareas\LEEME.md` | cómo funciona la carpeta de tareas | nada |
| `tools\estado.ps1` | git de sólo lectura, para los dos | nada |
| `tools\tareas.ps1` | dice qué subtarea toca | nada |
| `tools\preflight.ps1` | ¿esos ficheros están limpios en git? | nada |

Los tres de `tools\` son genéricos: descubren la raíz con `git rev-parse --show-toplevel` y no saben
nada del proyecto. Sólo hay que tocar lo que nombra la **tríada** (compilar, probar, formatear) y lo
que pone ejemplos con nombres de este dominio.

## Traspaso, en seis pasos

1. **Copiar** los nueve ficheros respetando rutas **y codificación**: los `.md` en UTF-8 **sin BOM**;
   los tres `tools\*.ps1` **con BOM**, o PowerShell 5.1 los lee como ANSI y rompe los acentos. En el
   destino, `docs\tareas\` nace vacía.
2. **Sustituir la tríada** por la del proyecto, en los cuatro sitios donde aparece.
3. **Ajustar la convención de rama** si el destino no usa `feature/`, `hotfix/` y `release/`.
4. **Comprobar que `origin/develop` existe.** `estado.ps1` mide contra esa referencia; si el destino
   integra en `main`, cámbiala en el script y en los dos agentes.
5. **Fijar el modelo** de cada agente en su frontmatter. Los identificadores son de cada instalación:
   los de este equipo no valen en otro.
6. **Probar el circuito** con una tarea de mentira: abrir rama, plan de una subtarea, aplicarla,
   cerrar. Si el cierre no imprime el commit de fusión, algo falta.

Al terminar, borrar `docs\tareas\finalizadas\`: es el histórico de este proyecto, no del kit.

## Lo que hay que cambiar: la tríada

Aparece en `copilot-instructions.md`, en los dos agentes y en `flujo-de-trabajo.md`. En este
proyecto es:

```
dotnet build UserManagement.sln -c Debug -t:Rebuild
dotnet test  UserManagement.sln -c Debug
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore
```

En el destino, los tres comandos equivalentes. Lo que **no** se cambia es la regla: build en verde,
pruebas en verde y formato limpio, **antes** de decir «hecho» y otra vez **antes** de fusionar. Un
merge limpio no es un merge correcto.

## Las lecciones que costaron un atasco

### La comprobación previa se atasca, y no es git

Entre la petición del agente y la ejecución del comando hay una **comprobación previa** del propio
asistente. De vez en cuando —en una sesión medida, **2 de 207 veces**— esa comprobación **arranca y
no termina nunca**. El síntoma es inconfundible:

- La llamada **no devuelve nada**: ni salida, ni error, ni petición de permiso.
- **El comando no se ha ejecutado**: no hay entrada nueva en `git reflog`, no hay `*.lock` en `.git`
  y el árbol sigue como estaba.
- En el registro de la sesión del CLI (`events.jsonl`) queda un `hook.start` **sin su `hook.end`**.
  Esa es la firma del fallo.

**No es un fallo de git y no se diagnostica como tal.** Con el mismo comando exacto
(`git pull --ff-only origin develop`) funcionó dos veces y se atascó la tercera: el comando no es la
causa, la puerta por la que pasa sí.

Quien ejecuta git **en su propia terminal no se bloquea nunca**, porque no pasa por esa puerta. Por
eso «a mí no me pasa» y «al asistente se le cuelga» son las dos verdades a la vez.

**Qué se hace cuando pasa:**

1. No dar el paso por hecho. Nunca «ya está» ni «supongo que se hizo».
2. Releer `tools\estado.ps1` y comparar con lo esperado.
3. Si el estado no ha cambiado, **relanzar sólo ese comando**. Casi siempre funciona a la segunda.
4. Si falla dos veces seguidas, parar y decirlo. No hay nada que arreglar en git.

### Un comando por llamada

Como la puerta falla de vez en cuando, **cada comando de git va en su propia llamada**, con una
espera de 20 a 30 segundos. Nunca encadenados con `;`.

No es estética: con un comando suelto, un atasco se detecta en medio minuto y se sabe qué paso falta;
con una cadena de cuatro, no se sabe en cuál se quedó. En el primer atasco se perdieron **once
minutos** en una cadena que ni siquiera llegó a ejecutarse.

### El merge del cierre

```
git merge --no-ff --no-edit <rama>
```

**Sin `-m`.** `--no-edit` deja que git escriba `Merge branch '<rama>' into develop`, que es el
formato de gitflow: un argumento menos y ni una comilla anidada dentro de otra.

**`--no-ff` no es adorno.** Sin él, si `develop` no se ha movido, git sólo adelanta la etiqueta y la
rama desaparece del dibujo: parece que esos commits se hicieron en `develop`.

**El `pull` del cierre casi siempre sobra.** Sobre un `develop` al día no cambia nada y gasta una
puerta más. Se ejecuta **sólo** si `estado.ps1` dice que va por detrás. En el cierre del 18 de
diciembre se saltó a mano, y era justo el comando que se había atascado dos veces.

### El modelo va en el frontmatter

Cada `.agent.md` admite un `model:` opcional. Si se pone, al elegir el agente el modelo del selector
**cambia solo**; si se omite, se usa el que esté seleccionado.

```
---
name: Analista
description: …
model: deepseek-v4.1-flash:cloud
---
```

Tres avisos que costaron una tarde:

- **El identificador es de la instalación, no del producto.** `deepseek-v4.1-flash:cloud` y
  `beam:cloud` son los de este equipo (proveedor BYOK/ollama). En otro no existirán. Se miran en el
  selector de modelo o en `model-identity.json` del estado de sesión del CLI.
- **Si el identificador no está en el catálogo, el agente cae al modelo del selector sin avisar.**
  No hay error; simplemente no cambia. Hay que verificarlo a ojo tras elegir el agente.
- **`tools:` es opcional y, si se omite, se habilitan todas.** Es lo recomendado en este kit. Si se
  especifica, los nombres **varían por plataforma** y un nombre mal escrito **quita la capacidad en
  silencio**: hay que confirmarlos en el panel Tools antes de darlos por buenos.

Requiere Visual Studio 18.4 o posterior.

### Un modelo lento para decidir, uno rápido para ejecutar

El analista razona; el programador ejecuta. Un modelo de razonamiento en el programador es peor que
inútil: cuando una ficha no encaje, **improvisará** en vez de parar y reportar. Ese papel necesita
obediencia, no criterio.

## Lo que no se copia

- `docs\tareas\finalizadas\` — es el histórico de este proyecto.
- `tools\generate-analysis-config.ps1` — específico de .NET y de sus analizadores.
- `.editorconfig`, `Directory.Build.props`, `.gitattributes` — son del proyecto, no del kit.
- `README.md`, si lo hay — describe la aplicación, no el método de trabajo.

## Por qué dos papeles y no tres

La versión 2 traía un tercer agente, **GitMaster**, el único que tocaba git. Se quitó por una razón
medida, no por gusto: **nunca fue un contrapeso**. El flujo era «el analista arregla, verifica la
tríada y para; el GitMaster comitea». El GitMaster no revisaba el diff, no juzgaba el arreglo y no
podía negarse salvo que la tríada estuviera en rojo, cosa que ya había comprobado el analista. Lo
único que añadía era teclear `git commit` y un salto de agente que el usuario tenía que recordar.

Lo que sí protegía se conserva, pero como **regla** en vez de como papel:

| Antes, por reparto de papeles | Ahora, por regla explícita |
|---|---|
| El programador no toca git | Sigue sin tocarlo: es su regla dura |
| Sólo el GitMaster mueve git | El analista, **sólo** con «comenzamos», «terminamos» o «comitea» |
| El GitMaster comitea rutas del plan | El analista también: rutas exactas, nunca `-A` |
| Al GitMaster se le pedía permiso en cada comando | `git*` **siempre pregunta** en el IDE |

El coste real del tercer papel era que el usuario tenía que recordar quién era quién. Ese coste se
pagó durante toda una tarde.
