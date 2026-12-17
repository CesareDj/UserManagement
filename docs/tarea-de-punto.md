# Ficha de subtarea

Una subtarea es la nota que escribe el analista para que otro modelo aplique un cambio **sin tener
que decidir nada**. También la lee una persona, así que si no se entiende a la primera, la ficha está
mal escrita.

## Todo va en el plan; la vía dice quién la aplica

El **plan** es de la tarea (`Plan_<TAREA>.md`) y dice **qué** y **por qué**. La **ficha** es de la
subtarea (`<TAREA>_nn.md`) y dice **cómo**, con el diff literal. Una no sustituye a la otra: el
programador no deduce código de la tabla del plan.

La **vía** no decide si hay ficha —todas la llevan— sino **quién la aplica y cuándo nace**:

| Vía | Cuándo | Quién la aplica | Dónde nace su ficha |
|---|---|---|---|
| **directa** | el cambio no puede romper la compilación ni la suite: una línea, un `??`, envolver una llamada en `Task.Run`. Sin tipos nuevos, sin firmas, sin `.resx`, sin pruebas | el analista, al cerrar la revisión | ya en `docs\tareas\finalizadas\`, con el diff aplicado |
| **tarea** | el cambio puede romper algo y habrá que iterar sobre errores: tipos nuevos, métodos reordenados, firmas, recursos, pruebas | el programador | en `docs\tareas\`, y se archiva al cerrarla |

La pregunta de la vía no es «¿sé hacerlo?» —siempre se sabe— sino «¿voy a tener que pelearme con el
compilador?». Si la respuesta es no, el analista aplica el cambio y escribe la ficha **después**,
como registro: no hay bucle que ahorrar, pero sí algo que dejar por escrito.

La ficha de una subtarea de vía directa **no es un contrato para el ejecutor**, es el registro del
cambio: qué se tocó, con qué diff y con qué verificación. Por eso se escribe cuando ya está
aplicada y no antes: mientras siga sin aplicar no hay nada que registrar, y un fichero abierto en
`docs\tareas\` sería una orden que el ejecutor no debe cumplir.

## Dónde van y cómo se llaman

El nombre del fichero **es** el identificador de la subtarea, y lleva delante el de la tarea:

```
docs\tareas\Plan_TAR22.md             <- el plan de la tarea
docs\tareas\TAR22_01.md               <- subtarea abierta: se puede ejecutar
docs\tareas\finalizadas\TAR22_01.md   <- subtarea cerrada: archivo, no se ejecuta nunca
```

Sin carpetas por tarea: el prefijo `TAR22_` agrupa el plan y sus subtareas en cualquier listado,
sobrevive a `dir` y a una búsqueda, y no hay que mantener ningún índice.

La numeración la pone el analista, `_01`, `_02`, en orden de ejecución, y **no se renumera nunca**:
si hace falta una en medio, se le da el siguiente número libre y se coloca donde toque en la tabla.

La **carpeta es el estado**, y no hay ninguna marca de «hecha» dentro del fichero. Al cerrarla, el
analista la mueve con `Move-Item` y rellena su fila en el plan.

`tools\tareas.ps1` lista las que hay:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Pendientes
powershell -NoProfile -ExecutionPolicy Bypass -File tools\tareas.ps1 -Todas
```

Sin modificador salen las abiertas, que son las únicas ejecutables; `-Todas` añade las archivadas. Y
si el plan y la carpeta no dicen lo mismo —una abierta que el plan da por hecha, o una archivada que
el plan da por pendiente—, la herramienta lo dice en voz alta.

## Cómo se lee

Siempre en este orden, y siempre lo llano primero:

1. **Qué** — una frase sin jerga. Si hace falta un diccionario, está mal.
2. **Por qué** — qué problema evita.
3. **Dónde** — fichero, método y líneas.
4. **El cambio** — código de antes y de después, **sólo las líneas que cambian**.
5. **Verificación** — comandos y resultado esperado.
6. **Deshacer** — cómo volver atrás, como orden para el GitMaster.

## Reglas de escritura

- **Nadie es «el usuario».** La ficha la lee el cliente o quien mantenga el código mañana, y para ese
  lector quien encarga y quien escribe son la misma voz. Se escribe «hay que estar a la última», no
  «el usuario pide estar a la última». El motivo, cuando hay que nombrarlo, va en impersonal: «se
  acuerda subir», «se decide no tocar».
- **Nada que no vaya a ejecutarse.** Antes de pedir una sobrecarga, un método auxiliar o una rama
  nueva, la ficha dice **quién la llama**. Si la respuesta es «nadie todavía», la subtarea no existe:
  KISS, YAGNI y DRY. Un auxiliar que sólo usa la rama que acabas de inventar tampoco se salva:
  sobran los dos. Código muerto compila, pasa la suite y no lo detecta nadie hasta que alguien
  pregunta para qué está. Las otras cinco guías de forma —SOLID, GRASP, Demeter, PIT y SLAP— están
  enteras en «Los principios» de `.github\agents\analista.agent.md`; la ficha no las repite, las
  cumple.
- **Cuatro espacios, nunca tabuladores**, dentro de los bloques de código. El repo usa espacios y
  `dotnet format --verify-no-changes` lo comprueba: un tabulador pegado desde la ficha rompe la
  verificación.
- **Sólo las líneas que cambian**, con dos o tres de contexto. Un método entero esconde el cambio y
  hace la ficha ilegible.
- **Sin `// TODO`** ni comentarios de relleno: lo que no se entiende se explica en «El cambio», no
  dentro del código.
- **Un fichero, casi siempre.** Si hacen falta dos, se listan los dos y se dice por qué; si son tres
  o más, es que son dos subtareas y se parten en dos.

## Plantilla

````markdown
# TAR22_01 — <título corto>

**Qué**: una frase, sin jerga.
**Por qué**: qué problema evita, en una frase.
**Dónde**: `ruta\al\fichero.cs`, método `NombreDelMetodo`, líneas 40-52.
**Toca**: 1 fichero.
**Riesgo**: bajo / medio / alto.
**Deshacer**: pedir al GitMaster `git checkout -- ruta\al\fichero.cs`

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

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
````

## Ejemplo relleno (sintético)

> Inventado para mostrar la forma. No es código del repo y no debe copiarse.

````markdown
# TAR22_01 — el nombre se concatena con `+` dentro de un bucle

**Qué**: cambiar la concatenación con `+` de `Unir` por un `StringBuilder`.
**Por qué**: cada `+=` crea una cadena nueva; con muchos elementos eso es basura para el GC.
**Dónde**: `Servicios\FormateadorDeNombres.cs`, método `Unir`, líneas 22-29.
**Toca**: 1 fichero.
**Riesgo**: bajo.
**Deshacer**: pedir al GitMaster `git checkout -- Servicios\FormateadorDeNombres.cs`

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

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
````
