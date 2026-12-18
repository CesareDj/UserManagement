# Tareas y subtareas

Esta carpeta es el estado del trabajo. Todo lo que hay aquí, en la raíz, está **abierto** y es
ejecutable; todo lo que está en `finalizadas\` está **cerrado** y no se ejecuta nunca.

## La carpeta es el estado

```
Plan_TAR22.md               <- el plan de la tarea abierta
TAR22_01.md                 <- subtarea abierta: se puede ejecutar
TAR22_02.md                 <- subtarea abierta
finalizadas\TAR22_01.md     <- subtarea cerrada: archivo
```

No hay marca de «hecha» dentro del fichero: se mueve, y con eso cambia de estado.

- **La tarea** la pone el usuario, con su número y su título (`TAR22`, «pantalla de inicio»).
- **El plan** lo escribe el analista al empezar: `Plan_TAR22.md`.
- **Las subtareas** también: `TAR22_01.md`, `TAR22_02.md`… numeradas en orden de ejecución y sin
  renumerar nunca.
- **El plan se borra al cerrar la rama.** No se guarda: lo que sobrevive son las subtareas
  archivadas y la tabla de «Qué se hizo», que es lo que se copia al backlog.

## Qué hay aquí ahora

Sólo `finalizadas\`, con el histórico del sistema anterior (`P1-nnn`). Es registro, no trabajo: no se
ejecuta, no se renumera y no se toca. En cuanto se abra la primera tarea con rama, aparecerán aquí su
plan y sus subtareas.

## Cómo se consulta

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Todas
```

Sin modificador salen las abiertas; `-Pendientes` filtra las que el plan da por pendientes; `-Todas`
añade las archivadas. Termina diciendo cuál es la siguiente.

## Quién mueve los ficheros

El **analista**, con `Move-Item`, cuando la subtarea está verificada y su fila del plan rellena. El
**programador** no mueve nada. El **analista** no toca esta carpeta con git salvo para borrar el plan
al cerrar la rama, y eso también con orden.
