# Flujo de trabajo con dos papeles

Un modelo **lento** (decide, escribe y mueve git cuando se lo ordenan) y uno **rápido** (escribe el
código). El papel se elige con el **selector de agente** del chat y el modelo con el **selector de
modelo**; no hace falta cambiar ficheros para probar combinaciones.

Para llevar este esquema a otro proyecto, ver `docs\kit\LEEME.md`.

## Glosario, antes de seguir

| Término | Qué es |
|---|---|
| **Tarea** | lo que el usuario pide, con su número y su título: `TAR22`, «pantalla de inicio». Se escribe una vez y no se renumera |
| **Plan** | `docs\tareas\Plan_<TAREA>.md`. De la tarea, no del proyecto. Vive dentro de la rama y se borra al cerrarla |
| **Subtarea** | `docs\tareas\<TAREA>_nn.md`. La unidad de trabajo: un fichero de producción como mucho |
| **Ficha** | el fichero de la subtarea. Dice **cómo**, con el diff literal |
| **Vía** | `directa` o `tarea`: quién aplica la subtarea y cuándo nace su ficha |
| **Rama** | `feature/`, `hotfix/` o `release/` + el número de tarea y un nombre corto |
| **Árbol limpio** | `tools\estado.ps1` no muestra cambios pendientes |
| **Preflight** | `tools\preflight.ps1`: ¿esos ficheros están limpios en git? |

## Reparto de papeles

| Papel | Qué hace | Dónde |
|---|---|---|
| **Analista** | diagnostica, escribe el plan y las subtareas, aplica las de vía directa, revisa diffs y mueve git **sólo con orden** | `.github\agents\analista.agent.md` |
| **Programador** | aplica una subtarea al pie de la letra y verifica | `.github\agents\programador.agent.md` |

Ninguno hace el trabajo de otro, y el programador **no toca git nunca**. La separación que de verdad
protege es esa: un contexto limpio que sólo ejecuta una ficha no racionaliza ni «mejora de paso».

Que el analista pueda comitear **no es un permiso, es una orden**: sin «comenzamos», «terminamos» o
«comitea» en ese mismo turno, no ejecuta nada que empiece por `git`. Lo que impide que se cuele un
cambio a `develop` no es el reparto de papeles sino la tríada y que tú pruebes el resultado.

## Las cuatro ruedas: agente, modelo, modo y permisos

- **Agente** — el papel. El agente elegido **es** el papel.
- **Modelo** — lento para el analista, rápido para el programador. El programador no razona: aplica
  una ficha y mira códigos de salida.
- **Modo** — `Interactivo` para los dos. Lo que protege no es el permiso, es la ficha y la revisión
  del diff.
- **Permisos** — `dotnet*` y `powershell*` auto-aprobados para no interrumpir cada dos minutos; `git*`
  **siempre pregunta**. No se niega —el analista lo necesita cuando se lo ordenan— pero cada comando
  de git pasa por tu confirmación, y esa pregunta es la puerta.

Los permisos **no son una barrera, son un aviso**: la regla «git sólo con orden» vive en
`.github\copilot-instructions.md`, que es texto, y el selector no la conoce. Si un día el agente
comitea sin que se lo hayas pedido, el turno está mal: se para y se reporta.

## El ciclo, paso a paso

### 0. Abrir la rama

Agente **Analista**, con la palabra **«comenzamos»**. Mira dónde estás y pregunta lo que toca según
el estado (el menú completo está en `.github\agents\analista.agent.md`, «El ciclo de git»). Con
tipo, número y nombre corto crea `<tipo>/<TAREA>_<NombreCorto>` desde `develop` actualizado y la sube
vacía, como copia de seguridad.

**Tipos:** `feature/` (funcionalidad nueva **y refactorización**), `hotfix/` (corrección urgente) y
`release/` (congelar una versión; no se propone hasta que haya versiones). **`master` no se toca.**

### 1. La tarea

El usuario da el número y el título. El **analista** escribe `docs\tareas\Plan_<TAREA>.md` y, a
partir de ahí, las subtareas `_01`, `_02`… numeradas en orden de ejecución.

Si es una **refactorización** —no hay tarea de cliente, se busca qué mejorar— es una tarea igual:
su rama, su plan, sus subtareas. No hay dos mecanismos.

### 2. Preflight

`tools\preflight.ps1 -Files <los de la ficha>` comprueba que esos ficheros están limpios. Si dice
`[ALTO]`, se para. El motivo no es la limpieza por la limpieza: es que **el diff que aparezca después
sea todo del que programa**. Si hay cambios a medias mezclados, no se puede revisar ni deshacer sin
arrastrarlos.

### 3. Ejecutar

- **Vía `tarea`** — agente **Programador**. Abre la ficha, aplica sólo eso, verifica y pega la salida.
- **Vía `directa`** — la aplica el **analista**, al final de la revisión, y su ficha nace ya
  archivada. No pasa por el programador.

### 4. Revisar

El analista mira el diff por radio de daño y archiva la subtarea: mueve el fichero a
`finalizadas\` y rellena su fila en el plan con la columna «Qué se hizo».

### 5. Probar

**El usuario prueba.** Cuando está conforme, dice «terminamos».

### 6. Cerrar la rama

Agente **Analista**, con la palabra **«terminamos»**, que ejecuta en este orden:

```
tríada · imprime la tabla del plan · fetch · merge origin/develop en la rama
tríada otra vez · push rama · switch develop · pull · merge --no-ff · push
borra la rama local y la remota · borra el plan · commit · push
```

**La tríada es la puerta.** Si sale en rojo, no fusiona y da el número exacto del error.

**Un comando por llamada**, nunca encadenados con `;`. La comprobación previa de cada llamada falla
de vez en cuando y deja la llamada sin respuesta: con un comando suelto se ve en medio minuto, con
una cadena no se sabe dónde se quedó. Si una llamada no vuelve, el paso **no** se ha ejecutado: se
relee `tools\estado.ps1` y se relanza sólo ese comando. Un atasco así no es un fallo de git.

**El conflicto se sufre en la rama, nunca en `develop`.** Si el merge choca, el analista escribe los
ficheros en «Conflictos de GIT» del plan (`ours` = la rama, `theirs` = `develop`), lo resuelve,
verifica y sólo entonces hace `git add` + `git commit --no-edit`. **Nunca aborta por iniciativa
propia**: eso tira el trabajo de la fusión.

**`--no-ff` no es adorno**: sin él, si `develop` no se ha movido, la rama desaparece del dibujo y
parece que esos commits se hicieron en `develop`.

**Borrar la rama va después del merge.** `-d` se niega a borrar una rama sin fusionar; `-D` la borra
a la fuerza y deja commits huérfanos.

## El informe de cierre: dos cestos

El turno del analista termina con dos cestos, las dos únicas preguntas que hay que contestar:

1. **Lo que encontré y apliqué** — una línea por subtarea.
2. **Lo que encontré y dejo al programador** — una línea por subtarea, con la ruta de la ficha.

Debajo, la salida de `tools\estado.ps1`. Sin razonamiento repetido y sin mensaje de commit: no hay
commit hasta que digas «terminamos» o «comitea».

## El plan no es del proyecto

Un plan troncal para toda la aplicación obliga a que cada rama lo edite, y entonces **cada merge
choca en ese fichero**. Por eso el plan es de la tarea, vive dentro de la rama y se borra al
cerrarla. Lo que sobrevive son las subtareas archivadas y la tabla que el analista imprime antes de
borrar: eso es lo que se copia a Jira o a la herramienta que pida el cliente.

## Cómo encuentra el programador su subtarea

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
```

Lista las subtareas **abiertas** del plan vigente y termina con `Siguiente: TAR22_01 ->
docs\tareas\TAR22_01.md`. Abre **ese** fichero y aplica **solo** ese. Si hay varias, hace la primera
y para: las demás son otra tanda.

La frase marca la tanda. «Haz la siguiente» es la primera de la lista; una ruta concreta es esa y sólo
esa; «haz todas» es la lista entera **de una en una**: aplica una, verifica, y sólo si sale en verde
pasa a la siguiente, hasta que no quede ninguna. Si una falla, el bucle se para ahí y lo reporta.

`finalizadas\` no se mira, no se ejecuta y no se mueve: ya está aplicado y verificado.

## Reglas de convivencia

- **Git sólo con orden.** El programador no lo toca nunca; el analista, sólo con «comenzamos»,
  «terminamos» o «comitea» en ese mismo turno. Para mirar el estado está `tools\estado.ps1`, que no
  necesita permiso.
- **Un commit por tarea.** Sin puntos de guardado intermedios: la rama es la unidad y el historial lo
  dice con el commit de fusión.
- **La carpeta es el estado.** Una subtarea abierta se ejecuta; una archivada, no.
- **Un fichero de producción por subtarea.** Si hacen falta tres, son dos subtareas.
- **Nadie cambia una prueba para que pase.**

## Lo que nunca se delega

- Decidir si algo está bien: lo prueba el usuario.
- Commitear sin que el usuario diga «terminamos» o «comitea».
- Tocar `master`.

## Frases que evitan el 80 % de los problemas

- «No toques nada más que lo que dice la ficha.» — corta el reformateo accidental.
- «Pega la salida de la verificación.» — corta el «creo que compila».
- «Para y reporta el desajuste con la línea exacta.» — corta la improvisación.
- «¿Quién llama a esto?» — corta el código muerto antes de escribirlo.

## Lo que este flujo no hace

- No publica en `master`: la integración continua es de `develop`.
- No etiqueta versiones: `release/` sólo se abre cuando exista esa convención.
- No resuelve merges solo.
- No guarda planes: el registro son las subtareas archivadas.

## Requisito de instalación

Visual Studio solo inyecta `.github\copilot-instructions.md` si está activada la casilla
**Tools > Options > All Settings > GitHub > Copilot > Copilot Chat > "Enable custom instructions to
be loaded from .github/copilot-instructions.md files and added to requests"**.

Los dos agentes viven en `.github\agents\` y el chat los lista en el **selector de agente**. Si no
salen, hay que reiniciar la ventana del chat para que relea la carpeta.
