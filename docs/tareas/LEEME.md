# Tareas de punto

Una tarea por punto del plan, y el nombre del fichero **es** el identificador del punto:

```
P1-324.md   <-  el punto P1-324 de PLAN.md
```

## La carpeta es el estado

No hay ninguna marca de «hecha» dentro del fichero. Está en un sitio o está en el otro:

```
docs\tareas\P1-324.md               <- abierta: se puede ejecutar
docs\tareas\finalizadas\P1-324.md   <- cerrada: archivo, no se ejecuta nunca
```

El Programador sólo mira el nivel superior. Lo que está en `finalizadas\` no lo ve, así que no
puede reejecutar un cambio ya aplicado aunque el plan diga otra cosa. Al cerrar un punto, el
analista mueve el fichero con `git mv` para no perder el historial.

Para ver qué hay y cuál toca:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Todas
```

Sin modificador salen las abiertas; `-Todas` añade las archivadas. La herramienta avisa si el plan y
la carpeta no dicen lo mismo: una tarea abierta cuyo punto ya está hecho, o una archivada cuyo
punto sigue pendiente.

## Todo punto lleva tarea

También los de **vía directa**. Esos los aplica el analista y su tarea nace ya en `finalizadas\`:
no es un contrato para el Programador, es la ficha del cambio, con el diff que se aplicó y la
verificación que lo respaldó. Así todo lo que se ha hecho en el repo tiene su fichero, y se puede
volcar a JIRA, TFS o donde haga falta sin reconstruirlo desde el historial de git.

La plantilla y las reglas de escritura están en `docs\tarea-de-punto.md`.
