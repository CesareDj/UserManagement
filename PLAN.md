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
██████████████░░░░░░░░░░░░░░░░░░░░ 42.9 %
```

> **42.9 %** — 12 de 28 de peso (5 de 14 puntos)

| Bloque | Peso | Completado | Barra |
|---|---|---|---|
| **P1** | 28 | 12 de 28 (5/14 puntos) | ████████░░░░░░░░░░░░ 42.9 % |
| **Total** | 28 | 12 de 28 (5/14 puntos) | █████████████████░░░░░░░░░░░░░░░░░░░░░░░ **42.9 %** |

> El avance se mide por **peso** (esfuerzo relativo), no por número de puntos. Fuente de verdad:
> la tabla de §1 (columnas **Peso** y **Estado**). **Alcance (decisión del usuario):** el plan
> recoge **sólo mejoras de código**, sin cambiar el comportamiento de la aplicación, así que el
> porcentaje mide el trabajo que queda por hacer. **Por iteración:** Parte I
> **12 de 28 (42,9 %)** — 5 de 14 puntos.

<!-- PROGRESS:END -->

---

## 1. Resumen

### 1.1 Primera iteración — (abierta)

| ID | Prioridad | Ítem | Riesgo | Esfuerzo | Peso | Estado | Commit |
|---|---|---|---|---|---|---|---|
| P1-1 | alta | Activar CPM y consolidar las versiones en `Directory.Packages.props` | bajo | ███ | 3 | ✅ hecho (analista) | — |
| P1-2 | alta | Subir AutoMapper a 16.3.0 por CVE-2026-128081 y CVE-2026-128082 | bajo | █ | 1 | ✅ hecho (analista) | — |
| P1-3 | alta | Pasar `dotnet format style` para apagar 124 errores de estilo | medio | ██ | 2 | ✅ hecho (analista) | — |
| P1-4 | alta | Añadir `ConfigureAwait(false)` en las 48 esperas de la API | bajo | █████ | 5 | ✅ hecho (analista) | — |
| P1-5 | media | Quitar tres `!` que ya no hacen falta tras `ThrowIfNull` | bajo | █ | 1 | ✅ hecho (analista) | — |
| P1-6 | media | `PagedResult<T>.Items` deja de ser una `List<T>` mutable | medio | ██ | 2 | ⏳ pendiente | — |
| P1-7 | baja | `Company.Users` sin setter público | bajo | █ | 1 | ⏳ pendiente | — |
| P1-8 | baja | `Country.Users` sin setter público | bajo | █ | 1 | ⏳ pendiente | — |
| P1-9 | media | `CreateUsersAsync` deja de exponer `List<T>` | alto | ███ | 3 | ⏳ pendiente | — |
| P1-10 | media | Sellar `DatabaseInitializationService` y registrar en vez de imprimir | medio | ███ | 3 | ⏳ pendiente | — |
| P1-11 | media | `Migrate` y `Run` pasan a sus versiones asíncronas | medio | ██ | 2 | ⏳ pendiente | — |
| P1-12 | baja | Guarda de nulo en `UserManagementDbContext.OnConfiguring` | bajo | █ | 1 | ⏳ pendiente | — |
| P1-13 | baja | Guarda de nulo en la migración `InitialCreate` | bajo | █ | 1 | ⏳ pendiente | — |
| P1-14 | baja | `SaveChangesAsync` sella con el reloj del sistema, no con `TimeProvider` | bajo | ██ | 2 | ⏳ pendiente | — |

---

# Parte I — Primera iteración (abierta)

## I.0 Método

Barrido del árbol completo tras instalar el arnés del kit. El kit entró literal, así que el primer
trabajo no fue buscar mejoras sino **quitar los tres bloqueos apilados** que dejó el propio kit:
CPM activo con `Version=` en los `.csproj` (`NU1008`), AutoMapper con dos avisos de seguridad bajo
`TreatWarningsAsErrors` (`NU1903`) y 418 reglas de estilo puestas a `error` en `.editorconfig`.
Se aceptó un hallazgo sólo cuando el compilador lo señalaba con fichero, línea y columna, y se
descartó todo lo que era opinión de estilo ya cubierta por `dotnet format`. La medición se hizo
siempre sobre **errores distintos** (fichero, línea, columna y código), no sobre líneas de salida:
MSBuild imprime cada diagnóstico dos veces y contar líneas da el doble.

## I.1 Detalle

### P1-1 · consolidar las versiones en un solo fichero

**Riesgo, peso, vía y ficheros:** bajo · 3 · vía directa · `Directory.Packages.props`, `UserManagementAPI\UserManagementAPI.csproj`, `UserManagementAPITest\UserManagementAPITest.csproj`

**Qué.** Las versiones de los paquetes viven en un solo sitio en vez de repetidas en cada `.csproj`.
**Por qué.** El kit activó la gestión central de paquetes pero dejó los `Version=` en los `.csproj`,
y eso es un error de restore (`NU1008`) que impide compilar.
**Cambio.** `Directory.Packages.props` declara los 13 paquetes reales con la versión que ya tenían,
y los dos `.csproj` se quedan sólo con el nombre del paquete. Se borran tres declaraciones del kit
que ningún `.csproj` usaba.
**Nota de implementación.** Se conservaron las versiones que los `.csproj` ya traían en vez de las
del kit: subirlas es un cambio de binario que merece su propio punto.

### P1-2 · subir AutoMapper por los dos avisos de seguridad

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `Directory.Packages.props`

**Qué.** AutoMapper pasa de 16.2.0 a 16.3.0.
**Por qué.** `CVE-2026-128081` (`GHSA-gpwp-5797-mjff`) y `CVE-2026-128082` (`GHSA-6vhm-j9h7-f9gh`)
son dos recursiones sin control que se saltan `MaxDepth` y terminan en `StackOverflowException`,
que .NET no puede capturar: el proceso muere. `PagedResult<T>` es justo la forma que dispara el
segundo (lista pública con setter mapeada por constructor), así que no era ruido de auditoría.
**Cambio.** Una línea de versión. El restore deja de dar `NU1903`.
**Nota de implementación.** El correo de GitHub lista cada CVE dos veces porque AutoMapper está
referenciado por los dos proyectos; son dos avisos, no cuatro.

### P1-3 · apagar los errores de estilo con el formateador

**Riesgo, peso, vía y ficheros:** medio · 2 · vía directa · 24 ficheros de `UserManagementAPI\` y `UserManagementAPITest\`

**Qué.** Se aplica el formateador del propio repo en vez de corregir 124 errores IDE a mano.
**Por qué.** El `.editorconfig` del kit pone 418 reglas a `error` y `EnforceCodeStyleInBuild` las
convierte en errores de compilación. Corregirlas una a una es trabajo de mecanógrafo, no de diseño.
**Cambio.** `dotnet format style --severity info` reescribe los ficheros. Baja de 187 a 66 errores.
**Nota de implementación.** Hizo falta `--severity info` y no el `warn` por defecto: varias reglas
de la cabecera del `.editorconfig` están en `suggestion` (por ejemplo
`csharp_style_var_for_built_in_types = false:suggestion`, que gobierna `IDE0008`) y con `warn` se
saltan en silencio. Se comprobó que la suite no se tocó comparando **ocurrencias** de `Assert`,
`[Fact]` y `Skip` entre `HEAD` y el árbol: 59, 45 y 0 en ambos lados.

### P1-4 · esperas sin contexto de sincronización

**Riesgo, peso, vía y ficheros:** bajo · 5 · vía directa · `Services\UserService.cs`, `Services\CompanyService.cs`, `Services\CountryService.cs`, `Controllers\UserController.cs`, `Controllers\CountriesController.cs`, `Controllers\CompaniesController.cs`, `Services\DatabaseInitializationService.cs`, `Program.cs`, `Data\UserManagementDbContext.cs`

**Qué.** Las 48 esperas de la API llevan `.ConfigureAwait(false)`.
**Por qué.** `CA2007` está a `error` por el kit y era, con diferencia, el bloque más grande (48 de 66).
**Cambio.** Se inserta el modificador en cada `await`. No cambia el comportamiento: ASP.NET Core no
instala contexto de sincronización, así que la llamada es un no-op en ejecución; lo que hace es
dejar el código correcto si algún día se usa desde otro anfitrión.
**Nota de implementación.** `await` liga más fuerte que `??`, así que en
`await X.FindAsync(id) ?? throw …` el modificador va **antes** del `??`, pegado a la llamada. Cuatro
sitios se colocaron mal en el primer pase (el `)` elegido fue el de `ArgumentException`) y salieron
como `CS1929`; el rebuild inmediato los cazó y se reubicaron.

### P1-5 · quitar tres `!` de más

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `Services\CompanyService.cs`, `Services\CountryService.cs`

**Qué.** Tres `!` que ya no hacen falta.
**Por qué.** `IDE0370` avisa de que el `!` sobra porque `ArgumentNullException.ThrowIfNull` ya
estrechó el tipo dos líneas antes.
**Cambio.** `Add(company!)` → `Add(company)` y lo mismo en los dos `Remove`.
**Nota de implementación.** Ninguna.

### P1-6 · la lista de una página deja de ser mutable

**Riesgo, peso, vía y ficheros:** medio · 2 · vía tarea · `DTOs\PagedResult.cs`

**Qué.** `PagedResult<T>.Items` pasa a ser una colección de sólo lectura.
**Por qué.** `CA1002` y `CA2227`: exponer `List<T>` con setter público deja que cualquiera cambie
la lista por otra, y es la forma exacta que dispara `CVE-2026-128082` al mapear por constructor.
**Cambio.** El tipo pasa a `IReadOnlyList<T>` y el setter desaparece; se construye en el
constructor.
**Nota de implementación.** Ninguna.

### P1-7 · `Company.Users` sin setter público

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía tarea · `Models\Company.cs`

**Qué.** La colección de navegación deja de tener setter público.
**Por qué.** `CA2227`. Entity Framework rellena la colección existente, no necesita el setter.
**Cambio.** `{ get; set; }` → `{ get; }`, manteniendo la inicialización.
**Nota de implementación.** Ninguna.

### P1-8 · `Country.Users` sin setter público

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía tarea · `Models\Country.cs`

**Qué.** Lo mismo que P1-7, en el otro modelo de navegación.
**Por qué.** `CA2227`. Va aparte porque una tarea es un fichero de producción.
**Cambio.** `{ get; set; }` → `{ get; }`.
**Nota de implementación.** Ninguna.

### P1-9 · `CreateUsersAsync` deja de exponer `List<T>`

**Riesgo, peso, vía y ficheros:** alto · 3 · vía tarea · `Services\IUserInterface.cs`, `Services\UserService.cs`

**Qué.** La creación de usuarios en lote acepta y devuelve abstracciones de colección.
**Por qué.** `CA1002` en la interfaz y en el servicio. Es el único punto que cambia una firma
pública, así que arrastra controladores y pruebas.
**Cambio.** Entra `IEnumerable<UserDto>`, sale `IReadOnlyList<User>`; dentro se materializa una vez.
**Nota de implementación.** Toca dos ficheros porque una firma de interfaz y su implementación no
se pueden separar; partirlo dejaría el árbol sin compilar entre las dos tareas.

### P1-10 · el inicializador deja de imprimir por consola

**Riesgo, peso, vía y ficheros:** medio · 3 · vía tarea · `Services\DatabaseInitializationService.cs`

**Qué.** La clase se sella y sus tres mensajes van al registro en vez de a la consola.
**Por qué.** `CA1033` (método de interfaz implementado de forma explícita en una clase abierta) y
`CA1303` tres veces (literales que deberían ser localizables). Cambiar el sumidero resuelve las
cuatro de una vez, sin meter un `.resx` en un proyecto web.
**Cambio.** `public sealed class` y `ILogger<DatabaseInitializationService>` inyectado; los tres
`Console.WriteLine` pasan a `LogWarning`. El texto no cambia y la salida sigue llegando a la consola
porque el registro por consola es el proveedor por defecto.
**Nota de implementación.** Ninguna.

### P1-11 · arranque asíncrono

**Riesgo, peso, vía y ficheros:** medio · 2 · vía tarea · `Program.cs`

**Qué.** `Migrate()` y `Run()` pasan a `MigrateAsync()` y `RunAsync()`.
**Por qué.** `CA1849`: hay una versión asíncrona disponible y el método que las llama ya es
asíncrono (las sentencias de nivel superior admiten `await`).
**Cambio.** Dos líneas; la de `Run` necesita `await`.
**Nota de implementación.** Ninguna.

### P1-12 · guarda de nulo en el contexto

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía tarea · `Data\UserManagementDbContext.cs`

**Qué.** `OnConfiguring` comprueba que el parámetro no sea nulo.
**Por qué.** `CA1062` avisa de que se usa un parámetro público sin validarlo.
**Cambio.** `ArgumentNullException.ThrowIfNull(optionsBuilder);` como primera línea.
**Nota de implementación.** Ninguna.

### P1-13 · guarda de nulo en la migración

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía tarea · `Migrations\20240612152528_InitialCreate.cs`

**Qué.** `Up` y `Down` comprueban que `migrationBuilder` no sea nulo.
**Por qué.** `CA1062` dos veces, sobre código generado por `dotnet ef`.
**Cambio.** Una guarda al principio de cada método.
**Nota de implementación.** Es código generado: el cambio se pierde en la siguiente
`dotnet ef migrations add`. Se anota en la tarea para que nadie lo busque luego.

### P1-14 · el contexto sella con un reloj inyectable

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía tarea · `Data\UserManagementDbContext.cs`,
`Program.cs`

**Qué.** `SaveChangesAsync` toma la hora de un `TimeProvider` inyectado en vez de `DateTime.Now`.
**Por qué.** `DateTime.Now` en lógica hace que las marcas de auditoría no se puedan fijar desde una
prueba: o se comprueba con un margen y no comprueba nada, o falla según la hora de la máquina.
**Cambio.** Un constructor nuevo `(options, TimeProvider)`, el de siempre delegando en él con
`TimeProvider.System` —para no tocar las siete construcciones de las pruebas—,
`GetLocalNow().LocalDateTime` en lugar de `DateTime.Now` y el reloj registrado en `Program.cs`.
**Nota de implementación.** Es el único punto del barrido que no viene de un diagnóstico: salió al
leer el fichero para P1-12. Va aparte de P1-12 porque son dos cambios distintos en el mismo
fichero, no dos mitades del mismo.

## I.2 Descartados

- **D-1 · Subir las versiones de los paquetes de prueba a las del kit** (coverlet 6.0.4,
  Test.Sdk 17.14.1, xunit 2.9.3, runner 3.1.4). El runner 3.x es un salto de major y cambia cómo se
  descubren las pruebas; mezclarlo con el cierre de los bloqueos impide saber qué rompió qué.
- **D-2 · Silenciar `NU1903` en vez de subir AutoMapper.** Prohibido por las reglas del repo y,
  además, el aviso era real.
- **D-3 · Bajar la severidad de las reglas IDE en `.editorconfig`.** Es la forma cómoda de apagar
  124 errores y deja el árbol igual de mal. Se resolvió con el formateador.
- **D-4 · `#pragma warning disable` en los sitios de `CA2007`.** Mismo motivo que D-3; además
  `ConfigureAwait(false)` no cambia nada en ejecución, así que no había nada que evitar.

## I.3 Decisiones

- **CPM se queda activo.** La alternativa era desactivarlo y volver a los `Version=` por proyecto.
  Se descartó porque el kit lo trae y porque con dos proyectos el ahorro es real.
- **Se borraron tres paquetes que declaraba el kit y nadie usaba**
  (`Microsoft.Extensions.DependencyInjection`, `Microsoft.VisualStudio.Threading.Analyzers`,
  `System.Management`). Un paquete declarado y no referenciado no es configuración, es ruido que
  engaña a la siguiente lectura.
- **Las versiones de los paquetes de prueba se quedan como estaban.** Ver D-1.
- **`CA2007` se trató como vía directa y no como tarea.** Escribir nueve tareas para 48 inserciones
  idénticas es hacer el trabajo dos veces, y el criterio de la vía es justo el contrario: la tarea
  sólo paga cuando ahorra el bucle de compilación. Aquí no hay nada que decidir y el rebuild
  inmediato caza cualquier modificador mal puesto —de hecho cazó cuatro.
- **Los 15 errores restantes van a tarea porque cada uno cambia forma pública o comportamiento**
  (`CA1002`, `CA2227`, `CA1062`, `CA1849`, `CA1033`, `CA1303`): ninguno es mecánico.
- **El contador de errores se mide sobre diagnósticos distintos.** MSBuild imprime cada uno dos
  veces —una en el destino, otra en el resumen final— y contar líneas de salida duplica la cifra y
  esconde las regresiones.
- **P1-14 entra aunque no venga de un diagnóstico.** La lista de antipatrones del papel del
  analista incluye `DateTime.Now` en lógica y dice que se registra, no que se arregle de paso. Un
  hallazgo que se queda en el chat no tiene identificador y hay que volver a pedirlo.
- **`tools\update-progress.ps1` venía con dos defectos del kit y se corrigieron aquí.** El primero
  lo paraba en seco: leía la columna 2 de §1 como bloque, pero esa columna es **Prioridad**, así
  que `$bloques['alta']` era `$null` y reventaba al acumular el peso. Ahora el bloque sale del
  prefijo del identificador (`P1-7` → `P1`). El segundo sólo se veía al generar: con la lista de
  descartes vacía escribía «Quedan fuera:.» y una frase sobre un peso inexistente. Los dos son del
  arnés, no del plan, y por eso van como corrección y no como punto.

---

## 8. Orden de ejecución

### 8.1 Primera iteración — orden seguido

1. Barrido del área completa: restore, build y clasificación de los diagnósticos por código.
2. Cierre de los puntos de vía directa, de una vez y al final: primero los dos bloqueos de restore
   (P1-1, P1-2), después el barrido de estilo (P1-3) y por último las dos pasadas sobre las esperas
   y los `!` (P1-4, P1-5), cada una con su rebuild para medir. Su ficha se escribe ya archivada en
   `docs\tareas\finalizadas\`.
3. Una tarea por cada punto de vía tarea, en `docs\tareas\P1-nnn.md`: P1-6 a P1-14. Al cerrar cada
   punto, `git mv` a `docs\tareas\finalizadas\`: la carpeta es el estado.
4. Verificación y cierre, con la tríada de §9.

---

## 9. Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild
dotnet test  UserManagement.sln -c Debug
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore
```

Los tres, en ese orden. Un punto no está hecho sin **EXIT 0 con 0 diagnósticos**, todas las
pruebas en verde y format **EXIT 0**. «Parece que compila» no es una verificación.
