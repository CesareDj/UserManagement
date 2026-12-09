# Tarea de punto

Una tarea es la nota que escribe el analista para que otro modelo aplique un cambio **sin tener
que decidir nada**. También la lee una persona, así que si no se entiende a la primera, la tarea
está mal escrita.

## ¿Hace falta una tarea?

No siempre. Una tarea contiene el diff literal, así que **cuesta lo mismo que el cambio**:
escribirla y aplicarla es escribir el código dos veces. Sólo compensa cuando ahorra el **bucle de
compilación**, que es justo lo que el modelo rápido hace bien.

| Vía | Cuándo | Quién la aplica |
|---|---|---|
| **directa** | el cambio no puede romper la compilación ni la suite: una línea, un `??`, envolver una llamada en `Task.Run`. Sin tipos nuevos, sin firmas, sin `.resx`, sin pruebas | el analista, al cerrar el barrido |
| **tarea** | el cambio puede romper algo y habrá que iterar sobre errores: tipos nuevos, métodos reordenados, firmas, recursos, pruebas | el ejecutor |

La pregunta no es «¿sé hacerlo?» —siempre se sabe— sino «¿voy a tener que pelearme con el
compilador?». Si la respuesta es no, **no escribas la tarea**: aplica el cambio y cierra el punto
tú. Un punto de vía directa no lleva tarea nunca, porque escribirla sería hacer el trabajo dos
veces.

La vía se decide al confirmar el hallazgo, a la vez que el peso, no al terminar la tarea. El
detalle del bucle está en `docs\flujo-de-trabajo.md`.

## Dónde van y cómo se llaman

`docs\tareas\P1-nnn.md`, donde `nnn` es el número del punto del plan.

El nombre del fichero **es** el identificador del punto. Así el plan y la tarea se encuentran
solos: el punto `P1-324` del plan tiene su tarea en `docs\tareas\P1-324.md`, sin que nadie tenga
que decir cuál es cuál ni mantener una lista aparte.

`tools\tareas.ps1` lista las que hay, cruzadas con el estado del plan:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
```

## Cómo se lee

Siempre en este orden, y siempre lo llano primero:

1. **Qué** — una frase sin jerga. Si hace falta un diccionario, está mal.
2. **Por qué** — qué problema evita.
3. **Dónde** — fichero, método y líneas.
4. **El cambio** — código de antes y de después, **sólo las líneas que cambian**.
5. **Verificación** — comandos y resultado esperado.
6. **Deshacer** — cómo volver atrás.

## Reglas de escritura

- **Cuatro espacios, nunca tabuladores**, dentro de los bloques de código. El repo usa espacios
  y `dotnet format --verify-no-changes` lo comprueba: un tabulador pegado desde la tarea rompe
  la verificación.
- **Sólo las líneas que cambian**, con dos o tres de contexto. Un método entero esconde el
  cambio y hace la tarea ilegible.
- **Sin `// TODO`** ni comentarios de relleno: lo que no se entiende se explica en «El cambio»,
  no dentro del código.
- **Un fichero, casi siempre.** Si hacen falta dos, se listan los dos y se dice por qué; si son
  tres o más, es que son dos puntos y se parten en dos tareas.


## Plantilla

````markdown
# P1-nnn — <título corto>

**Qué**: una frase, sin jerga.
**Por qué**: qué problema evita, en una frase.
**Dónde**: `ruta\al\fichero.cs`, método `NombreDelMetodo`, líneas 40-52.
**Toca**: 1 fichero.
**Riesgo**: bajo / medio / alto.
**Deshacer**: `git checkout -- ruta\al\fichero.cs`

## El cambio

Explicación en dos o tres líneas de qué se hace y qué se deja de hacer. Sin código.

## Código

Antes:

```csharp
// sólo las líneas que cambian, con dos o tres de contexto
```

Después:

```csharp
// el resultado, con el mismo contexto
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la tarea y qué hay de verdad. No improvises
una solución alternativa.
````

## Ejemplo relleno (sintético)

> Inventado para mostrar la forma. No es código del repo y no debe copiarse.

````markdown
# P1-999 — el nombre se concatena con `+` dentro de un bucle

**Qué**: cambiar la concatenación con `+` de `Unir` por un `StringBuilder`.
**Por qué**: cada `+=` crea una cadena nueva; con muchos elementos eso es basura para el GC.
**Dónde**: `Servicios\FormateadorDeNombres.cs`, método `Unir`, líneas 22-29.
**Toca**: 1 fichero.
**Riesgo**: bajo.
**Deshacer**: `git checkout -- Servicios\FormateadorDeNombres.cs`

## El cambio

Se acumulan las partes en un `StringBuilder` en vez de ir creando cadenas nuevas. El resultado
es exactamente el mismo texto.

## Código

Antes:

```csharp
var texto = string.Empty;
foreach (var parte in partes)
{
    texto += parte + ", ";
}
return texto;
```

Después:

```csharp
var texto = new StringBuilder();
foreach (var parte in partes)
{
    texto.Append(parte).Append(", ");
}
return texto.ToString();
```

Añadir `using System.Text;` arriba si no está.

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la tarea y qué hay de verdad. No improvises
una solución alternativa.
````
