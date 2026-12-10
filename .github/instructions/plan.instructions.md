---
description: Convenciones para editar PLAN.md sin romperlo
applyTo: "PLAN.md"
---

# Editar `PLAN.md`

## Antes de nada

`PLAN.md` es del usuario. **No se edita por iniciativa propia**: ni marcas de estado, ni
cierres de punto, ni partes nuevas. Se propone en el chat y se espera permiso.

## Estructura

Cada iteración `n` tiene cuatro piezas y las cuatro se tocan a la vez o no se toca ninguna:

1. `### 1.n Título — (cerrada al 100 %)` y su tabla en §1.
2. `# Parte XXXX — ...` con `## XXXN.0 Método`, `## XXXN.1 Detalle`, `## XXXN.2 Descartados`,
   `## XXXN.3 Decisiones`.
3. `### 8.n ... — orden seguido` en el anexo de orden de ejecución.
4. La cabecera del documento: número de iteraciones, rango `P1-7`…`P1-nnn`, conteo de pruebas.

## Tablas de §1

- Cabecera: `| ID | Prioridad | Ítem | Riesgo | Esfuerzo | Peso | Estado | Commit |`
- Estado: `⏳ pendiente`, `✅ hecho` o `✅ hecho (analista)`. El tercero sólo se usa cuando el
  analista aplicó el punto él mismo (vía directa); `update-progress.ps1` busca `hecho` en la celda,
  así que los tres cuentan igual para la barra, y el paréntesis es lo que deja constancia de quién
  lo hizo. Cualquier otro texto se toma como punto descartado o se ignora.
- La columna **Commit** se queda siempre en `—`. Nunca se rellena hacia atrás.
- **Peso** es un entero; **Esfuerzo** son `█` repetidos, uno por unidad de peso.
- El rótulo de la iteración lleva `(abierta)` o `(cerrada al 100 %)` y debe coincidir con la
  tabla. Un rótulo que dice «abierta» con todos los puntos en `✅` es un fallo real.

## Descartados

Van en `§XXXN.2` con identificador `D-nnn` correlativo, una línea de qué se descartó y por qué.
Descartar es trabajo hecho: no se borra la idea, se documenta.

## Desviaciones

Si la implementación se apartó de lo que decía el punto, se añade un párrafo
**Nota de implementación** al `§XXXN.1` con la desviación concreta. No se reescribe el punto
para que parezca que se cumplió.

## Vía del punto

Cada punto de `§XXXN.1` dice cómo se aplica, en la línea de riesgo, peso y ficheros:

```
**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `Services\ValidationService.cs`
```

`vía directa` = lo aplica el analista y su ficha **nace ya archivada** en
`docs\tareas\finalizadas\`; mientras el punto está pendiente no hay fichero, porque un fichero
abierto sería una orden para el ejecutor. `vía tarea` = lo aplica el ejecutor: su tarea nace en
`docs\tareas\` y se archiva al cerrarla. **Todo punto acaba con su ficha**, sea cual sea la vía; lo que
cambia es quién la escribe y cuándo. El criterio está en `docs\flujo-de-trabajo.md`. No se añade una
columna a las tablas de §1: `tools\update-progress.ps1` cuenta las columnas desde el final y se
rompería.

## Identificadores

La serie `P1-n` es única y continua desde `P1-7` hasta el último punto. Un punto nuevo toma el
siguiente número libre; nunca se reutiliza ni se renumera.

## Barra de progreso

No se edita a mano: la regenera `tools\update-progress.ps1` a partir de las tablas. Al añadir
una iteración hay que añadir su entrada a `$Partes` en ese script (`{ Clave = '1.n'; Romano =
'XXXX' }`). `-Check` verifica sin escribir.

## Mensajes de commit

Sin acentos ni caracteres no ASCII, con el identificador entre paréntesis al final:
`tipo(ambito): descripcion en minusculas (P1-nnn)`.

**Sin firma, sin coautoría, sin colofón.** Nada de `Co-authored-by`, ni de
`Generated with`, ni de ninguna línea que atribuya el cambio a una herramienta. El repositorio
tiene una sola voz y el trabajo es del usuario.
