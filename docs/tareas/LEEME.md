# Tareas de punto

Una tarea por punto del plan, y el nombre del fichero **es** el identificador del punto:

```
P1-324.md   <-  el punto P1-324 de PLAN.md
```

Para ver qué hay y cuál toca:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
```

La plantilla y las reglas de escritura están en `docs\tarea-de-punto.md`.

**No todos los puntos tienen tarea.** Los de **vía directa** —cambios que no pueden romper la
compilación— los aplica el analista y no aparecen aquí. Que un punto del plan no tenga fichero en
esta carpeta es normal, no un olvido: el criterio está en `docs\flujo-de-trabajo.md`.
