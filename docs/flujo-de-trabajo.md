# Flujo de trabajo con tres papeles

Un modelo **lento** (decide), uno **rápido** (escribe el código) y uno **rápido** (mueve git). El
papel se elige con el **selector de agente** del chat y el modelo con el **selector de modelo**; no
hace falta cambiar ficheros para probar combinaciones.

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
| **Analista** | diagnostica, escribe el plan y las subtareas, aplica las de vía directa, revisa diffs | `.github\agents\analista.agent.md` |
| **Programador** | aplica una subtarea al pie de la letra y verifica | `.github\agents\programador.agent.md` |
| **GitMaster** | abre la rama, la cierra y la fusiona. Único que toca git | `.github\agents\gitmaster.agent.md` |

Ninguno hace el trabajo de otro. Y la separación que más importa: **el que decide que algo está
hecho no es el que lo pone en `develop`**. Si se juntan, desaparece la única comprobación que hay
entre «creo que está bien» y «está en la rama buena».

## Las cuatro ruedas: agente, modelo, modo y permisos

- **Agente** — el papel. Se elige en el selector; el agente elegido **es** el papel.
- **Modelo** — lento para el analista, rápido para el programador y el GitMaster. El GitMaster no
  razona: ejecuta comandos y mira códigos de salida. Un modelo de razonamiento ahí es peor que
  inútil, porque cuando un merge dé conflicto **improvisará**.
- **Modo** — `Interactivo` + `Permitir todo` para los tres. Lo que protege no es el permiso, es el
  reparto de papeles y la revisión del diff.
- **Permisos** — **aquí está el cambio importante.** Copilot pregunta antes de ejecutar herramientas
  y se para, y con `git` eso es la mitad de las interrupciones. La solución no es contestar «sí»
  cada vez: es **negar `git*`** en las reglas de auto-aprobación del terminal, dejando permitidos
  `dotnet*` y `powershell*`. Con eso el analista y el programador **no pueden** lanzar git ni
  queriendo — tendrían que pedir permiso, y su ficha les prohíbe pedirlo. El GitMaster sí pregunta,
  y ahí contestas tú.

Los permisos **no son una barrera, son un aviso**: la regla «git es del GitMaster» vive en
`.github\copilot-instructions.md`, que es texto, y el selector de permisos no la conoce. Por eso la
negación en el IDE es lo que la hace real. Si un día el agente consigue ejecutar git, el turno está
mal: se para y se reporta.

## El ciclo, paso a paso

### 0. Abrir la rama

Agente **GitMaster**. Se le saluda o se le dice «comenzamos» y él mira dónde estás antes de
proponer nada:

| Lo que ve | Lo que pregunta |
|---|---|
| HEAD suelto | «No estás en ninguna rama. No toco nada» |
| Merge a medias | «Hay un merge sin terminar. ¿Lo termino o lo aborto?» |
| En `develop`, limpio | «¿Abrimos rama? Dame tipo, número de tarea y nombre corto» |
| En `develop`, con cambios | «¿Me los llevo a una rama nueva?» (`switch -c` se los lleva) |
| En rama, limpia o sucia | «¿Seguimos o cerramos?» |

Con los tres datos crea `<tipo>/<TAREA>_<NombreCorto>` desde `develop` actualizado y la sube vacía,
como copia de seguridad.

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

Agente **GitMaster**, que ejecuta en este orden:

```
tríada · imprime la tabla del plan · fetch · merge origin/develop en la rama
tríada otra vez · push rama · switch develop · pull · merge --no-ff · push
borra la rama local y la remota · borra el plan · commit · push
```

**La tríada es la puerta.** Si sale en rojo, no fusiona y da el número exacto del error.

**Un comando por llamada.** Los dieciséis pasos se ejecutan de uno en uno, nunca encadenados con
`;`. La comprobación previa de cada llamada falla de vez en cuando y deja la llamada sin respuesta:
con un comando suelto se ve en medio minuto y se repite, con una cadena no se sabe dónde se quedó.
Si una llamada no vuelve, el paso **no** se ha ejecutado; se relee `tools\estado.ps1` y se relanza
sólo ese comando. Un atasco así no es un fallo de git.

**El conflicto se sufre en la rama, nunca en `develop`.** Por eso el `merge origin/develop` va
antes: si choca, `develop` no ha visto nada. El GitMaster **no resuelve, no aborta y no comitea**:
escribe los ficheros en «Conflictos de GIT» del plan, con la clave `ours` = la rama y `theirs` =
`develop`, y para. El analista crea la subtarea siguiente, arregla el conflicto y verifica; entonces
el GitMaster hace `git add` + `git commit --no-edit` y sigue.

**`--no-ff` no es adorno.** Sin él, si `develop` no se ha movido, git sólo adelanta la etiqueta y la
rama desaparece del dibujo: parece que esos commits se hicieron directamente en `develop`. Con
`--no-ff` queda el commit de fusión, y por eso borrar la rama después no borra nada.

**Borrar la rama va después del merge, siempre.** `git branch -d` (minúscula) se niega a borrar una
rama sin fusionar; `-D` la borra a la fuerza y los commits quedan huérfanos.

## El informe de cierre: dos cestos, siempre

El turno del analista termina con dos cestos y nada más, porque son las dos únicas preguntas que el
usuario tiene que contestar:

1. **Lo que encontré y apliqué** — una línea por subtarea.
2. **Lo que encontré y dejo al programador** — una línea por subtarea, con la ruta de la ficha.

Debajo, la salida de `tools\estado.ps1`. Sin razonamiento repetido: ya está en el plan. Sin mensaje
de commit preparado: el commit no es suyo.

## El plan no es del proyecto

Un plan troncal para toda la aplicación obliga a que cada rama lo edite, y entonces **cada merge
choca en ese fichero**. Por eso el plan es de la tarea, vive dentro de la rama y se borra al
cerrarla. Lo que sobrevive son las subtareas archivadas y la tabla que el GitMaster imprime antes de
borrar: eso es lo que se copia a Jira o a la herramienta que pida el cliente.

## Cómo encuentra el programador su subtarea

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
```

Saca las subtareas **abiertas** del plan vigente y termina con `Siguiente: TAR22_01  ->
docs\tareas\TAR22_01.md`. Abre **ese** fichero y aplica **solo** ese. Si hay varias, hace la primera
y para: las demás son otra tanda.

`finalizadas\` no se mira, no se ejecuta y no se mueve: lo que está ahí ya está aplicado y
verificado.

## Reglas de convivencia

- **El permiso de git no se hereda porque no existe.** El analista y el programador no lo tienen
  nunca. El GitMaster lo tiene siempre, pero sólo actúa con «comenzamos» y «terminamos».
- **Un commit por tarea.** No hay puntos de guardado intermedios: la rama es la unidad y el historial
  lo dice con el commit de fusión.
- **La carpeta es el estado.** Una subtarea abierta se ejecuta; una archivada, no.
- **Un fichero de producción por subtarea.** Si hacen falta tres, son dos subtareas.
- **Nadie cambia una prueba para que pase.**

## Lo que nunca se delega

- Decidir si algo está bien: lo prueba el usuario.
- Resolver un conflicto de merge: lo hace el analista, no el GitMaster.
- Commitear sin que el usuario diga «terminamos».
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

Los tres agentes viven en `.github\agents\` y el chat los lista en el **selector de agente**. Si no
salen, hay que reiniciar la ventana del chat para que relea la carpeta.
