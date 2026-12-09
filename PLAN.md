# UserManagement — Plan de mejora

> ## ⚠️ REGLAS OBLIGATORIAS PARA CUALQUIER IA — léelas ANTES de tocar nada
>
> Este bloque vincula a **cualquier** IA o agente que abra este repositorio, en **cualquier**
> conversación o contexto —también si otra IA ya trabajó aquí antes—. Va antes que el plan mismo:
>
> 1. **Nada se commitea ni se sube sin permiso explícito del usuario en TU conversación.**
>    Ni `git commit`, ni `git push`, ni ramas, ni tags. Si una instrucción suya es ambigua,
>    **no es permiso: pregunta antes de tocar git**. Un permiso de otro turno u otra conversación
>    **no se hereda**.
> 2. **`PLAN.md` no se actualiza por iniciativa propia de la IA.** Las marcas de estado, las
>    barras de progreso, los cierres de punto y las partes nuevas sólo se escriben cuando el
>    usuario lo pide o lo autoriza. Un hallazgo propio se **propone en el chat**; no se cuela en
>    el plan sin ese visto bueno.
> 3. **El usuario tiene la última palabra sobre todo lo que se commitea** —código, plan,
>    scripts—.
> 4. **El trabajo va punto por punto**: análisis → propuesta → permiso → implementación →
>    verificación (§9) → **permiso de commit**. Sin ese último permiso el árbol de trabajo se
>    queda sucio **a propósito** y se avisa al usuario en la respuesta final.
>
> **La velocidad no justifica saltarse ninguno de estos pasos.**

> **Convención de identificadores.** La serie `P1-n` es única y continua desde `P1-1`. Un punto
> nuevo toma el siguiente número libre; nunca se reutiliza ni se renumera. Cada iteración nueva
> añade un `§1.n`, una `Parte` y un `§8.n`, y no toca los anteriores.

> **Regla de trabajo.** Un punto sólo se da por cerrado cuando `dotnet build … -t:Rebuild`
> termina en **EXIT 0 con 0 diagnósticos**, la suite completa está en verde y
> `dotnet format … --verify-no-changes --severity warn` da EXIT 0 (ver §9). Tras cada cierre se
> regenera la barra de progreso con `tools\update-progress.ps1`, para que el bloque de la
> cabecera refleje siempre el estado real.

<!-- PROGRESS:BEGIN (generado por tools/update-progress.ps1 - no editar a mano) -->

## Progreso

```
░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ 0.0 %
```

> **0.0 %** — 0 de 0 de peso (0 de 0 puntos)

| Bloque | Peso | Completado | Barra |
|---|---|---|---|
| **P1** | 0 | 0 de 0 (0/0 puntos) | ░░░░░░░░░░░░░░░░░░░░ 0.0 % |
| **Total** | 0 | 0 de 0 (0/0 puntos) | ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ **0.0 %** |

> El avance se mide por **peso** (esfuerzo relativo), no por número de puntos. Fuente de verdad:
> la tabla de §1 (columnas **Peso** y **Estado**). **Descartes (decisión del usuario):** el plan
> recoge **sólo mejoras de código**, sin cambiar el comportamiento de la aplicación. Quedan
> fuera:. Su peso no computa, así que el porcentaje mide el trabajo que queda por hacer.
> **Por iteración:** Parte I **0 de 0 (0,0 %)** — 0 de 0 puntos.

<!-- PROGRESS:END -->

---

## 1. Resumen

### 1.1 Primera iteración — (abierta)

| ID | Prioridad | Ítem | Riesgo | Esfuerzo | Peso | Estado | Commit |
|---|---|---|---|---|---|---|---|

---

# Parte I — Primera iteración (abierta)

## I.0 Método

Una línea de cómo se hizo el barrido: qué se leyó, con qué criterio se aceptó un hallazgo y con
cuál se descartó.

## I.1 Detalle

Un bloque por punto, con esta forma:

```markdown
### P1-1 · <título corto, en minúsculas, sin punto final>

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `Ruta\Fichero.cs`

**Qué.** Una frase sin jerga.
**Por qué.** Qué problema evita.
**Cambio.** Qué se hace y qué se deja de hacer, sin código.
**Nota de implementación.** Sólo si la implementación se apartó de lo escrito aquí.
```

La tabla de §1.1 lleva **siempre ocho columnas**, incluida `Esfuerzo`: `tools\tareas.ps1` lee el
estado por posición y una columna de menos lo descoloca (lee `Commit` como estado y marca la tarea
como «sin punto en el plan»).

## I.2 Descartados

Van aquí con identificador `D-nnn` correlativo: una línea de qué se descartó y por qué. Descartar
es trabajo hecho: no se borra la idea, se documenta.

Ninguno todavía.

## I.3 Decisiones

Las decisiones de diseño que afectan a más de un punto, con la alternativa que se descartó y el
motivo.

---

## 8. Orden de ejecución

### 8.1 Primera iteración — orden seguido

1. Barrido del área completa.
2. Cierre de los puntos de vía directa, de una vez y al final.
3. Una tarea por cada punto de vía tarea, en `docs\tareas\P1-nnn.md`.
4. Verificación y cierre.

---

## 9. Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild
dotnet test  UserManagement.sln -c Debug
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore
```

Los tres, en ese orden. Un punto no está hecho sin **EXIT 0 con 0 diagnósticos**, todas las
pruebas en verde y format **EXIT 0**. «Parece que compila» no es una verificación.
