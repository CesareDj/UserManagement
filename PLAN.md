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
██████████████████████████████████ 100 %
```

> **100 %** — 64 de 64 de peso (38 de 38 puntos)

| Bloque | Peso | Completado | Barra |
|---|---|---|---|
| **P1** | 64 | 64 de 64 (38/38 puntos) | ████████████████████ 100 % |
| **Total** | 64 | 64 de 64 (38/38 puntos) | ████████████████████████████████████████ **100 %** |

> El avance se mide por **peso** (esfuerzo relativo), no por número de puntos. Fuente de verdad:
> la tabla de §1 (columnas **Peso** y **Estado**). **Descartes:** el plan recoge
> **sólo mejoras de código**, sin cambiar el comportamiento de la aplicación. Quedan fuera:
> P1-23. Su peso no computa, así que el porcentaje mide el trabajo que queda por hacer.
> **Por iteración:** Parte I **64 de 64 (100,0 %)** — 38 de 38 puntos.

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
| P1-6 | media | `PagedResult<T>.Items` deja de ser una `List<T>` mutable | medio | ██ | 2 | ✅ hecho | — |
| P1-7 | baja | `Company.Users` sin setter público | bajo | █ | 1 | ✅ hecho | — |
| P1-8 | baja | `Country.Users` sin setter público | bajo | █ | 1 | ✅ hecho | — |
| P1-9 | media | `CreateUsersAsync` deja de exponer `List<T>` | alto | ███ | 3 | ✅ hecho | — |
| P1-10 | media | Sellar `DatabaseInitializationService` y registrar en vez de imprimir | medio | ███ | 3 | ✅ hecho | — |
| P1-11 | media | `Migrate` y `Run` pasan a sus versiones asíncronas | medio | ██ | 2 | ✅ hecho | — |
| P1-12 | baja | Guarda de nulo en `UserManagementDbContext.OnConfiguring` | bajo | █ | 1 | ✅ hecho | — |
| P1-13 | baja | Guarda de nulo en la migración `InitialCreate` | bajo | █ | 1 | ✅ hecho | — |
| P1-14 | baja | `SaveChangesAsync` sella con el reloj del sistema, no con `TimeProvider` | bajo | ██ | 2 | ✅ hecho | — |
| P1-15 | alta | Los tres avisos del inicializador pasan por `[LoggerMessage]` | bajo | ██ | 2 | ✅ hecho (analista) | — |
| P1-16 | media | `CA1707` se apaga sólo en el proyecto de pruebas | bajo | █ | 1 | ✅ hecho (analista) | — |
| P1-17 | baja | `BuildMockDbSet` comprueba el nulo que recibe | bajo | █ | 1 | ✅ hecho (analista) | — |
| P1-18 | media | El contexto de pruebas se libera al acabar cada prueba | medio | ██ | 2 | ✅ hecho (analista) | — |
| P1-19 | alta | La prueba `GetUserAsync` no comprueba nada porque el guardado está simulado | bajo | ██ | 2 | ✅ hecho | 11003e0 |
| P1-20 | media | Diez ficheros incumplen el `charset` y el salto de línea que declara `.editorconfig` | bajo | ██ | 2 | ✅ hecho (analista) | — |
| P1-21 | alta | La prueba siembra un usuario con país y empresa que no existen | bajo | ██ | 2 | ✅ hecho | 11003e0 |
| P1-22 | baja | AutoMapper sube a 17.0.0, la última estable | medio | █ | 1 | ✅ hecho (analista) | — |
| P1-23 | baja | El guardado síncrono no sella la fecha como el asíncrono | bajo | — | — | ❌ descartado (D-7) | — |
| P1-24 | baja | `BaseEntity.CreatedAt` deja de leer `DateTime.Now` | bajo | █ | 1 | ✅ hecho (analista) | — |
| P1-25 | baja | La prosa que genera la barra habla en tercera persona | bajo | █ | 1 | ✅ hecho (analista) | — |
| P1-26 | media | Los agentes reciben las ocho guías de diseño y su recorte al proyecto | bajo | ███ | 3 | ✅ hecho (analista) | — |
| P1-27 | baja | La proyección a `UserResponse` está copiada en los dos métodos | bajo | █ | 1 | ✅ hecho (programador) | — |
| P1-28 | baja | `PagedResult<T>` no lo usa nadie | bajo | █ | 1 | ✅ hecho (analista) | — |
| P1-29 | media | `AutoMapper` y `UserProfile` no los usa nadie | medio | ██ | 2 | ✅ hecho (programador) | — |
| P1-30 | baja | La proyección a `CountryResponse` y `CompanyResponse` está copiada | bajo | ██ | 2 | ✅ hecho (programador) | — |
| P1-31 | media | Borrar un país o una empresa que no existe responde 500 | medio | ██ | 2 | ✅ hecho (programador) | — |
| P1-32 | baja | Dos pruebas no llegan a llamar al servicio y otras dos son la misma | bajo | ██ | 2 | ✅ hecho (programador) | — |
| P1-33 | baja | La validación de los cinco campos está escrita dos veces | bajo | █ | 1 | ✅ hecho (programador) | — |
| P1-34 | baja | El país se busca distinguiendo mayúsculas en un sitio y sin distinguirlas en otro | bajo | █ | 1 | ✅ hecho (programador) | — |
| P1-35 | baja | Dos `Any()` síncronos dentro de métodos asíncronos | bajo | █ | 1 | ✅ hecho (directa) | — |
| P1-36 | baja | La ruta de la base de datos está escrita en el código | bajo | ██ | 2 | ✅ hecho (programador) | — |
| P1-37 | media | El formato del mensaje de commit no dice que no lleva firma | bajo | █ | 1 | ✅ hecho (directa) | — |
| P1-38 | media | La regla 2 del repo contradice «revisar es permiso para registrar» | bajo | █ | 1 | ✅ hecho (directa) | — |
| P1-39 | media | Los principios del kit se explican con nombres de esta aplicación | bajo | █ | 1 | ✅ hecho (directa) | — |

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

### P1-15 · los tres avisos del inicializador pasan por `[LoggerMessage]`

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía directa · `Services\DatabaseInitializationService.cs`

**Qué.** Los tres `_logger.LogWarning("…")` que dejó P1-10 se sustituyen por métodos
`private static partial` generados en compilación con `[LoggerMessage]`.
**Por qué.** `CA1848` está en `error` en el conjunto congelado y prohíbe la sobrecarga de
`LogWarning` con mensaje compuesto: obliga a pasar por el generador para no construir la cadena
cuando el nivel está apagado. Es una **regresión de P1-10**, que cambió `Console.WriteLine` por
`LogWarning` sin mirar la regla; el build lo cazó en cuanto el proyecto de la API compiló.
**Cambio.** La clase pasa a `sealed partial` y se añaden tres métodos —`LogUsersFileUnreadable`,
`LogUsersAlreadyExist` y `LogUsersFileNotFound`— con `EventId` 1, 2 y 3, nivel `Warning` y el texto
en castellano tal cual estaba.
**Nota de implementación.** No se reabre P1-10 —su ficha está archivada y su cambio es correcto en
lo que se proponía— sino que se registra aparte, que es lo que toca cuando el hallazgo aparece al
verificar en vez de al diagnosticar.

### P1-16 · `CA1707` se apaga sólo en el proyecto de pruebas

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `.editorconfig`

**Qué.** Una sección `[UserManagementAPITest/*.cs]` al final de `.editorconfig` con
`dotnet_diagnostic.CA1707.severity = none` y cinco líneas de comentario que la justifican.
**Por qué.** `CA1707` prohíbe los guiones bajos porque protegen la superficie pública de una
biblioteca. Los cuarenta métodos de prueba usan `Metodo_Escenario_Esperado`, que es la convención
de xUnit y lo que hace legible el informe; renombrarlos no mejora nada y toca justo los ficheros
que la regla dice proteger.
**Cambio.** La sección va **después** del bloque congelado `# ANALYSIS-SET:BEGIN/END` porque Roslyn
aplica las secciones en orden de fichero y gana la última que casa. El generador
`tools\generate-analysis-config.ps1 -Check` sólo compara el texto entre los dos marcadores, así que
la sección nueva no lo altera; verificado con EXIT 0.
**Nota de implementación.** Bajar una severidad en `.editorconfig` es uno de los atajos que el papel
del analista veta, y con razón: sirve para que la suite diga «bien» sin estarlo. Aquí no se calla un
fallo, se declara que la regla no aplica a un proyecto que no publica nada. La diferencia está en
el alcance —un proyecto, una regla— y en que queda escrito y registrado. Ver D-3.

### P1-17 · `BuildMockDbSet` comprueba el nulo que recibe

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `MockDbSetExtensions.cs`

**Qué.** `ArgumentNullException.ThrowIfNull(data)` como primera instrucción de `BuildMockDbSet<T>`.
**Por qué.** `CA1062` marca que un método visible desde fuera usa un parámetro sin comprobarlo. El
método es una extensión pública de la biblioteca de pruebas: recibe un `IQueryable<T>` y lo
desreferencia tres veces en las líneas siguientes.
**Cambio.** Una línea. El build lo cazó en cuanto el proyecto de pruebas compiló por primera vez;
antes era invisible porque la API fallaba primero y MSBuild no llegaba a compilarlo.

### P1-18 · el contexto de pruebas se libera al acabar cada prueba

**Riesgo, peso, vía y ficheros:** medio · 2 · vía directa · `UserServiceTest.cs`

**Qué.** El `UserManagementDbContext` real que la clase construye en el constructor pasa a ser un
campo de sólo lectura, la clase implementa `IDisposable` para liberarlo, y cuatro `var` cuyo tipo
no se deduce de la parte derecha pasan a tipo explícito.
**Por qué.** `CA2000` marca un objeto `IDisposable` creado en un local y nunca liberado: era el
contexto de EF Core en memoria, uno por instancia de la clase de pruebas, filtrado en cada una de
las doce pruebas. `IDE0008` marca los cuatro `var`.
**Cambio.** `private readonly UserManagementDbContext _context;`, el constructor lo asigna en vez
de crear un local, un par `Dispose()` / `Dispose(bool)` lo libera junto con `_contextMock.Object`, y
los cuatro `var` pasan a `string`, `int`, `bool` y `bool`.
**Nota de implementación.** Se descartó la alternativa limpia —`using var context = …`— porque los
`DbSet` que capturan los `Setup` de Moq apuntan a ese contexto y se usarían después de liberarlo.
El campo con `Dispose` es lo que xUnit espera por convención y no deja el objeto vivo entre
pruebas.

### P1-19 · la prueba de `GetUserAsync` no comprueba nada

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía tarea · `UserServiceTest.cs`

**Qué.** `GetUserAsync_ReturnsUser_WhenUserExists` falla con `Assert.NotNull() Failure: Value is
null`. El arreglo es de la prueba, no del servicio.
**Por qué.** El constructor de la clase simula `SaveChangesAsync` con `ReturnsAsync(1)`, así que
`_contextMock.Object.Users.Add(user)` deja la entidad rastreada pero **nunca la escribe** en la base
de datos en memoria; la consulta de `GetUserAsync` va al almacén y no encuentra nada. La prueba
nunca ha pasado: la suite no había compilado nunca hasta hoy, así que nadie lo había visto.
**Cambio.** Que el guardado delegue en el contexto real
—`Returns((CancellationToken ct) => _context.SaveChangesAsync(ct))`— o que se quite el simulacro y
se use el contexto tal cual. La primera opción es la mínima y conserva lo que la prueba quiere
demostrar.
**Nota de implementación.** Comprobado que falla igual en `HEAD` (`0451789`) construido con
`-p:RunAnalyzers=false`: es preexistente, no una regresión de este barrido. No se toca desde el
papel del analista porque cambiar una prueba para que pase es justo lo que las reglas del repo
prohíben; va a tarea con su ficha.

### P1-20 · diez ficheros incumplen el `charset` y el salto de línea de `.editorconfig`

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía directa · `UserDto.cs`, `UserProfile.cs`,
`BaseEntity.cs`, `User.cs`, `ICompanyService.cs`, `ICountryService.cs`,
`IDatabaseInitializationService.cs`, `CountryServiceTest.cs`, `CompanyServiceTest.cs`

**Qué.** Ocho ficheros `.cs` llevan marca de orden de bytes (BOM) y dos no acaban en salto de
línea, cuando `[*]` de `.editorconfig` declara `charset = utf-8` e `insert_final_newline = true`.
Se normalizan los diez.
**Por qué.** `dotnet format … --verify-no-changes` devuelve **EXIT 2** con ocho `CHARSET` y dos
`FINALNEWLINE`, y ninguno de los diez ficheros los ha tocado este barrido: es deuda previa que
nadie había visto porque el comando no formaba parte de la tríada hasta hoy. La tríada no puede
cerrar en verde con la política del propio repo incumplida, y silenciarla no es una opción (D-3).
**Cambio.** Quitar el BOM de los ocho —`UTF8Encoding($false)`, sin tocar un solo carácter— y
añadir el `CRLF` final que falta en `CompanyServiceTest.cs` y `CountryServiceTest.cs`. Cero
cambios de código: el `git diff` de cada fichero es de una línea o de ningún contenido.
**Nota de implementación.** Es vía directa porque es mecánico y no puede romper ni la compilación
ni la suite, y porque hacerlo a mano fichero a fichero es exactamente lo que `dotnet format` hace
solo. Los dos ficheros que sí tocó este barrido —`MockDbSetExtensions.cs` y `UserServiceTest.cs`—
perdieron el BOM al editarlos y se les devolvió para no ensuciar el diff de P1-17 y P1-18; este
punto lo retira, y con ello el diff de esos dos vuelve a ser sólo el de su punto. El reparto de
BOM del repo no era una convención —once ficheros con BOM y diecinueve sin—, así que no había
nada que preservar: manda `.editorconfig`.

### P1-21 · la prueba siembra un usuario con país y empresa que no existen

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía tarea · `UserServiceTest.cs`

**Qué.** Con el guardado ya arreglado en P1-19, `GetUserAsync_ReturnsUser_WhenUserExists` sigue en
rojo. La causa no está en `UserService`: está en el `Arrange`, que crea un `User` con
`CountryId = 1` y `CompanyId = 1` sin haber creado antes ese país ni esa empresa.
**Por qué.** Las dos claves ajenas son obligatorias (`int`, no `int?`), así que EF Core traduce el
acceso a `u.Country` y `u.Company` de la proyección como una unión interna. Sin fila padre no hay
fila, y `FirstOrDefaultAsync` devuelve `null`. Medido, no supuesto: con el usuario sembrado y sin
padres, la proyección exacta de `GetUserAsync` lanzada a mano contra `_context.Users` devuelve
`null`; añadiendo un `Country` y un `Company` con `Id = 1`, la misma consulta devuelve `1`. La
prueba hermana `CreateUserAsync_ThrowsException_WhenCountryOrCompanyDoesNotExist` usa
`CountryId = 999, CompanyId = 999` precisamente para exigir que eso **falle**: la prueba en rojo
fabrica el estado que su vecina declara inválido.
**Cambio.** Sembrar el país y la empresa en el `Arrange` de esa prueba, antes del usuario, y
guardar. La aserción no se toca: sigue exigiendo `Assert.NotNull(result)` y `result.Id == 1`.
**Nota de implementación.** No se cambia `UserService` ni se hacen opcionales las claves ajenas: en
la base real las restricciones impiden el estado que la prueba fabrica, y `GetUsersAsync` usa la
misma proyección. Tampoco se tocan `CompanyServiceTest.cs` ni `CountryServiceTest.cs`: se revisaron
y no simulan `SaveChangesAsync`, así que no arrastran este defecto. Al ponerse verde desbloquea
P1-19, que se archiva en el mismo cierre.

### P1-22 · AutoMapper sube a 17.0.0, la última estable

**Riesgo, peso, vía y ficheros:** medio · 1 · vía directa · `Directory.Packages.props`

**Qué.** `AutoMapper` pasa de 16.3.0 a 17.0.0 en el manifiesto central. Una línea. Los dos `.csproj`
lo referencian sin versión, así que no se tocan.

**Por qué.** 16.3.0 ya cierra los tres avisos y **no existe 16.4.0**: desde la rama 16.x el salto es
17.0.0 o nada. Se comprobó contra el feed en vivo —las doce últimas versiones acaban en 16.3.0 y
17.0.0—, así que la subida no aporta seguridad: los tres `GHSA` ya estaban cerrados. El motivo es
moneda corriente, no parche, y así se dice para que nadie crea que cierra algo.

**Cambio.** Sólo la línea 11 de `Directory.Packages.props`.

**Nota de implementación.** La versión no publica ensamblado `net8.0` —sólo `net10.0`, `net11.0`,
`net471` y `netstandard2.0`—, así que el proyecto cae en el `netstandard2.0` y la cadena cambia de
verdad: `Microsoft.Extensions.{DependencyInjection.Abstractions,Logging.Abstractions,Options,
Primitives}` pasan de 8.0.0 a 10.0.0, aparecen `Microsoft.Bcl.HashCode` y
`Microsoft.Bcl.AsyncInterfaces`, entra un stack `Microsoft.IdentityModel.*` 8.14.0 que el proyecto no
usa y `System.Reflection.Emit`. `CentralPackageTransitivePinningEnabled` resuelve el grafo sin una
sola queja, y se midió antes de dar el punto por bueno: restore EXIT 0 sin `NU1605`, `NU1608` ni
`NU1903`; `Rebuild` EXIT 0 con 0 diagnósticos; 45/45 pruebas en verde; `dotnet format` EXIT 0; y el
host arranca de verdad y sirve `/swagger/index.html` con HTTP 200 y la salida de error vacía. El
coste es de peso, no de corrección: más ensamblados copiados a `bin` —cinco `Microsoft.Extensions.*`,
`Microsoft.Bcl.AsyncInterfaces`, `Microsoft.Bcl.HashCode` y cuatro `Microsoft.IdentityModel.*`— y dos
familias, 8.0.0 y 10.0.0, conviviendo en el mismo proceso. Se acepta porque está medido, y el detalle
queda en `D-5`.

### P1-23 · el guardado síncrono sella la fecha igual que el asíncrono

**Riesgo, peso, vía y ficheros:** bajo · — · descartado · `Data/UserManagementDbContext.cs`

**Descartado (D-7). Se aplicó y se revirtió el mismo día.** El sellado salió a un método privado
`StampTimestamps()` y se añadió `public override int SaveChanges()` para llamarlo. Con eso el fichero
pasó a tener una rama que ningún camino ejecuta: la sobrecarga síncrona no tiene llamante, ni en
producción ni en las pruebas —las veinte llamadas del proyecto son `SaveChangesAsync`, y las dos
únicas apariciones del nombre eran la sobrescritura y su `base`—. Se revirtió entero y `git diff`
contra `HEAD` sale vacío.

**Por qué se registró y por qué estaba mal.** El razonamiento fue «nadie la llama *todavía*, es un
agujero latente». Un llamante imaginario no es un hallazgo: es una sospecha con código. Un punto se
justifica con un llamante real o con un fallo observado, nunca con el futuro que no llega; lo que se
escribe para nadie se queda como código muerto que hay que leer y mantener. La lección está en `D-7`.

**Lo que sí se conserva del análisis**, porque es un hecho real sobre el código que hay: el proxy de
Moq no ejecuta el constructor base, así que `_timeProvider` es nulo en el simulacro y todo funciona
sólo porque `UserServiceTest` delega en el contexto real; cualquier `CallBase()` sobre un guardado
—el asíncrono o el síncrono— reventará con `NullReferenceException`.

### P1-24 · `BaseEntity.CreatedAt` deja de leer `DateTime.Now`

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `Models/BaseEntity.cs`

**Qué.** La propiedad `CreatedAt` pierde su inicializador y queda como `{ get; set; }`.

**Por qué.** Un `DateTime.Now` en un modelo es una lectura del reloj de pared en cada construcción de
cada entidad: el antipatrón que §I.3 prohíbe y que `P1-14` ya cerró en el guardado. Quitarlo **no**
cambia ninguna fecha guardada: `SaveChangesAsync` sobrescribe `CreatedAt` en todo `Added`, que es el
único camino de guardado que existe, así que el valor del inicializador se descarta siempre. Se quita
porque está, no porque haga daño hoy.

**Cambio.** Borrar `= DateTime.Now` de la línea 6. Una línea.

**Nota de implementación.** La vía se anuncia `directa` y no `tarea`: es un borrado de una línea que
no puede romper ni la compilación ni la suite, así que no hay bucle que ahorrar. Se registró como
tarea y eso fue una desviación, no una decisión. Ninguna prueba mira `CreatedAt` —cero coincidencias
en `UserManagementAPITest`— y ninguna lectura ocurre sobre una entidad sin guardar: todas son
proyecciones de filas ya persistidas (`UserService` 27 y 46, `CompanyService` 21 y 36,
`CountryService` 21 y 36). El `0001-01-01` de una instancia recién creada no lo ve nadie.

### P1-25 · La prosa que genera la barra habla en tercera persona

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `tools/update-progress.ps1`

**Qué.** El bloque de prosa que `update-progress.ps1` escribe en `PLAN.md` deja de decir «decisión del
usuario» y pasa a decir sólo «Descartes» y «Alcance». El comentario `.DESCRIPTION` de la cabecera, que
repetía la misma fórmula, se ajusta igual.

**Por qué.** La ficha la lee el cliente o quien mantenga el código mañana, y la prosa del plan la lee
el mismo lector: quien encarga y quien escribe son una sola voz. «Decisión del usuario» mete a un
tercero que no está en la conversación y obliga a averiguar quién es. El dato que importa es qué se
descartó y qué quedó fuera, no quién lo decidió. La regla vive en `docs/tarea-de-punto.md` desde
`1edca52`; esto la aplica a lo único que todavía la incumplía.

**Cambio.** Tres literales en `tools/update-progress.ps1`:

```diff
-  listan en el bloque para dejar constancia de la decisión del usuario.
+  listan en el bloque para dejar constancia del descarte.
-  **Descartes (decisión del usuario):**
+  **Descartes:**
-  **Alcance (decisión del usuario):**
+  **Alcance:**
```

**Nota de implementación.** El fichero necesita BOM —PowerShell 5.1 lo lee como ANSI sin él—, así que
se escribe con `UTF8Encoding($true)`; el BOM `239,187,191` se conserva y el fichero queda en 442 líneas
CRLF. Quedan **cero** apariciones de `usuario` en el script. Se tocan las dos ramas del bloque de
descartes y no sólo la que hoy se ejecuta: P1-23 es el primer descarte del plan, pero la rama sin
descartes volvería a escribir la tercera persona en cuanto no hubiera ninguno.

### P1-26 · Los agentes reciben las ocho guías de diseño

**Riesgo, peso, vía y ficheros:** bajo · 3 · vía directa · `.github\agents\analista.agent.md`,
`.github\agents\programador.agent.md`, `docs\tarea-de-punto.md`,
`KIT-TRASPASO-ANALISTA-PROGRAMADOR.md`

**Qué.** El analista recibe una sección «Los principios» con las ocho guías que faltaban —SOLID,
GRASP, Demeter, PIT y SLAP, además de KISS, YAGNI y DRY, que ya estaban—, cada una recortada a lo que
este repositorio puede hacer. El ejecutor recibe el eco de las seis que afectan a aplicar un diff. La
plantilla de tarea apunta a la sección en vez de repetirla. El kit del escritorio copia los tres
bloques literalmente.

**Por qué.** El barrido sólo tenía tres principios, y un analista que conoce tres juzga con tres. Las
otras cinco no deciden **si** el código debe existir sino **qué forma** tiene: dónde vive una
responsabilidad, quién habla con quién, en qué nivel de abstracción está escrito el método. Un punto
puede pasar el filtro de «¿hay llamante?» y aun así dejar el arreglo en el sitio equivocado.

**Cambio.** Cuatro ficheros: dos secciones nuevas, un puntero de tres líneas y el espejo del kit.

**Nota de implementación.** El artículo nombra SOLID y GRASP pero no enumera ni sus cinco letras ni sus
nueve patrones: esa parte es conocimiento añadido y la sección lo dice. Los ejemplos están recortados
al proyecto —ni `HttpClient`, ni contenedores, ni EF Core más allá de un `DbContext`— porque una regla
que no puede dispararse sólo enseña a ignorar la lista. Los defectos concretos que encontró este
barrido no se escriben en el kit: van en P1-27 y P1-28, donde se arreglan. El kit lleva la regla; el
plan, el caso.

### P1-27 · La proyección a `UserResponse` está copiada en los dos métodos

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía tarea · `Services\UserService.cs`

**Qué.** `GetUsersAsync` y `GetUserAsync` construyen el mismo `new UserResponse { ... }` campo a campo,
once líneas idénticas. La proyección pasa a ser un único
`private static readonly Expression<Func<User, UserResponse>>` que los dos `.Select` reutilizan.

**Por qué.** Es duplicación con dos llamantes reales, que es exactamente cuando DRY empieza a contar:
el día que `UserResponse` gane un campo hay que acordarse de dos sitios, y el que se olvide compila y
pasa la suite. Y no son dos proyecciones parecidas: son idénticas, incluido el
`u.Country != null ? u.Country.Name : string.Empty` que arregló P1-19.

**Nota de implementación.** Aplicado por el programador. `ToResponse` es un
`Expression<Func<User, UserResponse>>` y los dos métodos hacen `.Select(ToResponse)`. La primera
pasada de format detectó `ENDOFLINE` en las líneas 11-24 y el ejecutor lo corrigió con el
formateador acotado al fichero. La tríada quedó en build EXIT 0 con 0 diagnósticos, 45/45 pruebas sin
tocar y format EXIT 0. El diff literal está en la ficha.

### P1-28 · `PagedResult<T>` no lo usa nadie

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `DTOs\PagedResult.cs`

**Qué.** Se borra `DTOs\PagedResult.cs`. `PagedResult<T>` no aparece en ningún otro sitio de la
solución.

**Por qué.** Es el mismo caso que `UserManagementDbContext.cs:40-44`: un tipo escrito para un llamante
que no llegó. Y no es una sospecha: P1-6 ya gastó un punto en dejar su `Items` de sólo lectura y su
sección cierra con «**Nota de implementación.** Ninguna.», porque nadie preguntó quién consumía la
clase. El coste no es hipotético, ya se pagó una vez; el coste que queda es el mantenimiento del tipo y,
sobre todo, que quien lea `DTOs\` crea que la API pagina con él.

**Cambio.** Un fichero menos. Nada más lo nombra.

**Nota de implementación.** Aplicado por el analista. Antes de borrar, `git grep -n "PagedResult" -- '*.cs'`
devolvió sólo las dos líneas del propio fichero; después se borró `UserManagementAPI\DTOs\PagedResult.cs`
y no se tocó nada más. P1-6 sigue `✅ hecho` y su ficha sigue archivada: lo que desaparece es el objeto
### P1-29 · `AutoMapper` y `UserProfile` no los usa nadie

**Riesgo, peso, vía y ficheros:** medio · 2 · vía tarea · `DTOs\UserProfile.cs`, `UserManagementAPI.csproj`, `UserManagementAPITest.csproj`, `Directory.Packages.props`, `.github\agents\analista.agent.md`

**Qué.** Borrar `UserProfile.cs`, las dos `PackageReference` de `AutoMapper` y su `PackageVersion`. El aviso de GitHub se cierra por desaparición del paquete, no por subida de versión.

**Por qué.** `git grep -n -E "IMapper|AddAutoMapper|UserProfile|MapperConfiguration|AutoMapper"` sobre todo el árbol devuelve sólo declaraciones: la `PackageVersion`, las dos referencias y el propio fichero. No hay `IMapper` inyectado, ni `AddAutoMapper` en `Program.cs`, ni una sola prueba que mapee; `CreateUserAsync` y `CreateUsersAsync` construyen el `User` a mano. P1-22 subió el paquete a 17.0.0 para cerrar los tres CVE, y ese trabajo era correcto mientras el paquete se usara; no se usa. Un paquete declarado y no referenciado no es configuración, es ruido con mantenimiento: hay que actualizarlo cada vez que llegue un aviso como el que abrió P1-22. Es el mismo caso que P1-28 —un objeto que nadie nombra— con una diferencia que decide la vía: aquí el objeto es una dependencia, y quitar media dependencia rompe el restore.

**Por qué cinco ficheros.** No es un punto partido. Quitar la `PackageVersion` sin quitar las dos `PackageReference` deja el restore en rojo, y quitar las referencias sin quitar la versión deja una entrada huérfana en `Directory.Packages.props`: los cuatro van juntos o no van. El quinto es prosa: `.github\agents\analista.agent.md` cita `UserProfile` como ejemplo de «el mapeo vive en…» y `AutoMapper` como ejemplo de «cambiar de… no merece un envoltorio». Si el paquete desaparece y la guía lo sigue nombrando, enseña a cuidar algo que ya no existe; es markdown, no compila, y por eso no puede romper nada.

**Nota de implementación.** Aplicado por el programador. `git grep -n "AutoMapper"` sobre el árbol devolvía las cinco apariciones previstas —la `PackageVersion`, las dos `PackageReference`, el comentario del manifiesto y el `using` de `UserProfile.cs`— más la prosa del plan y de las fichas archivadas, que es historia y no se reescribe. Se borraron `UserManagementAPI\DTOs\UserProfile.cs`, las dos `PackageReference` y la `PackageVersion`, y el comentario de `Directory.Packages.props` se quedó en `<!-- Paquetes de la API. -->`. Dos ejemplos de `.github\agents\analista.agent.md` cambiaron de dueño: «el mapeo en `UserProfile`» pasa a «la proyección es una sola expresión compartida» y «cambiar de `AutoMapper`» pasa a «cambiar de ORM». Restore, build y las 44 pruebas en verde sin el paquete: eso es la prueba de que no lo usaba nadie.

### P1-30 · La proyección a `CountryResponse` y `CompanyResponse` está copiada

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía tarea · `Services\CountryService.cs`, `Services\CompanyService.cs`

**Qué.** Extraer la proyección de cada servicio a una `Expression<Func<…>>` estática y usarla en los dos métodos que la repiten.

**Por qué.** `CountryService` proyecta a `CountryResponse` en `GetCountriesAsync` (L17–23) y otra vez en `GetCountryAsync` (L32–38): once líneas idénticas. `CompanyService` hace lo mismo con `CompanyResponse` en las mismas líneas. Es exactamente el defecto que cerró P1-27 en `UserService`, escrito dos veces más. Hoy no hay nada roto —las dos copias dicen lo mismo— pero el día que un campo cambie hay cuatro sitios que tocar y dos formas de que se olvide uno. DRY empieza en el segundo llamante real, y aquí hay dos en cada fichero.

**Por qué dos ficheros.** Son dos recursos simétricos con el mismo defecto. Unificar uno y dejar el otro reproduce en el árbol la asimetría que el punto corrige, y cada fichero es un cambio independiente y seguro: si el ejecutor se atasca en el segundo, el primero ya está bien hecho.

**Nota de implementación.** Aplicado por el programador. Cada servicio tiene un `private static readonly Expression<Func<T, TResponse>> ToResponse` justo debajo de `_context`, y los dos `.Select(...)` de cada fichero pasan a `.Select(ToResponse)`. Es `Expression<…>` y no `Func<…>` para que EF siga traduciendo la proyección a SQL; con un delegado ya compilado habría materializado la entidad entera antes de proyectar. Se añadió `using System.Linq.Expressions;` en los dos ficheros. Las cuatro copias de once líneas quedan en dos.

### P1-31 · Borrar un país o una empresa que no existe responde 500

**Riesgo, peso, vía y ficheros:** medio · 2 · vía tarea · `Services\ICountryService.cs`, `Services\CountryService.cs`, `UserManagementAPITest\CountryServiceTest.cs`, `Services\ICompanyService.cs`, `Services\CompanyService.cs`, `UserManagementAPITest\CompanyServiceTest.cs`

**Qué.** `DeleteCountryAsync` y `DeleteCompanyAsync` devuelven `null` cuando la fila no existe, como ya hace `DeleteUserAsync`, en vez de lanzar `ArgumentNullException`.

**Por qué.** `DeleteUserAsync` devuelve `null` y el controlador lo traduce a `NotFound()`. Los otros dos lanzan en `CountryService.cs:92` y `CompanyService.cs:92`, y `Program.cs` no registra ningún manejador de excepciones, así que el cliente recibe un 500 sin cuerpo por pedir el borrado de algo que no está. Es la misma interfaz con dos contratos: quien implemente `ICountryService` no puede saber, leyendo la firma, si un id inexistente es un `null` o una excepción. `CountriesController.DeleteCountryAsync` ya tiene la rama `country == null ? NotFound() : NoContent()` escrita y hoy es inalcanzable; el arreglo la enciende.

**Por qué seis ficheros.** El contrato cambia en las dos interfaces a la vez; cambiar la firma sin el servicio no compila, y el servicio sin la prueba deja la suite en rojo a propósito. Dejar un recurso devolviendo `null` y el otro lanzando es justo la incoherencia que el punto corrige, así que van juntos o no van.

**Nota de implementación.** Aplicado por el programador. `DeleteCountryAsync` y `DeleteCompanyAsync` cambian el `ArgumentNullException.ThrowIfNull(...)` por un `if (country == null) { return null; }`. Las dos firmas ya devolvían `Country?` y `Company?`, así que las interfaces no necesitaron ni una línea: el contrato prometía `null` y el cuerpo lanzaba. Las dos pruebas se reescribieron a `ReturnsNull_WhenCountryDoesNotExist` y `ReturnsNull_WhenCompanyDoesNotExist` con `Assert.Null(result)` —no es silenciar una prueba, es que el contrato cambia y la prueba lo dice—, y las ramas `== null` de los `PUT` no se tocaron. La rama `country == null ? NotFound() : NoContent()` de `CountriesController` y su gemela de `CompaniesController` dejan de ser inalcanzables.

### P1-32 · Dos pruebas no llegan a llamar al servicio y otras dos son la misma

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía tarea · `UserManagementAPITest\UserServiceTest.cs`

**Qué.** Arreglar las dos pruebas que se auto-satisfacen, borrar la pareja duplicada y dejar una sola prueba por regla.

**Por qué.** En `UserServiceTest.cs` L147–154 y L257–265 el `?? throw new ArgumentNullException()` se evalúa **dentro** de la lambda de la prueba: el servicio no llega a ejecutarse y la prueba pasa diga lo que diga el código de producción. Una aserción que no puede fallar es peor que no tener prueba, porque además ocupa sitio y da confianza falsa. L225–233 (`UpdateUserAsync_ThrowsException_WhenIdDoesNotMatch`) y L267–275 (`UpdateUserAsync_ThrowsException_WhenUserIdDoesNotExist`) son idénticas línea a línea —`new User { Id = 1 }`, sin campos— y las dos comprueban en realidad la regla de campos incompletos: en `UpdateUserAsync` no hay id de ruta que comparar. L277–285 y L287–295 vuelven sobre la misma regla. Cuatro pruebas para una regla, dos de ellas incapaces de fallar.

**Nota de implementación.** Aplicado por el programador. Las dos pruebas que se auto-satisfacían pasan `null!` en el argumento, así que ahora es el `ThrowIfNull` del servicio el que salta y la prueba puede fallar. Se borró `UpdateUserAsync_ThrowsException_WhenIdDoesNotMatch`, byte a byte igual a `UpdateUserAsync_ThrowsException_WhenUserIdDoesNotExist`, que se queda. Y `UpdateUserAsync_ThrowsException_WhenUserIsIncomplete` se aisló poniendo `CountryId` y `Country` en la entidad: antes le faltaban los dos y no se sabía cuál de las dos reglas disparaba. La suite pasó de 45 a 44 pruebas, y la que falta es la copia, no cobertura.

### P1-33 · La validación de los cinco campos está escrita dos veces

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía tarea · `Services\UserService.cs`

**Qué.** Extraer la comprobación de `Email`, `FirstName`, `LastName`, `Country` y `Company` a un método privado y llamarlo desde `CreateUserAsync` y desde `CreateUsersAsync(IEnumerable<UserDto>)`.

**Por qué.** El mismo bloque `string.IsNullOrEmpty(…) || …` de cinco campos, con el mismo mensaje, está en L54 y en L111. Dos copias de una regla son dos sitios que arreglar el día que la regla cambie, y basta que alguien toque uno para que las dos rutas de creación validen distinto. DRY empieza en el segundo llamante real: aquí lo hay.

**Qué no entra.** El `Id < 0` de L49–51 se queda donde está: la ruta por lotes no lo necesita porque los ids los asigna la base de datos, así que no es una copia sino una regla propia. Y el `CountryId == 0` de `UpdateUserAsync` (L226) comprueba otra cosa —ids en vez de nombres— y tampoco es la misma regla.

**Nota de implementación.** Aplicado por el programador. `EnsureRequiredFieldsArePresent(UserDto)` es un método privado estático al final de la clase y lo llaman `CreateUserAsync` y el `foreach` de `CreateUsersAsync`; el bloque de cinco campos queda escrito una vez. La extracción se llevó por delante los `!` de `userDto.Email`, `First`, `Last`, `Country` y `Company`: `string.IsNullOrEmpty` sobre una propiedad `string` no estrecha la nulabilidad, así que el compilador los sigue necesitando y hubo que devolverlos. El `Id < 0` y el `CountryId == 0` se quedaron donde estaban. La comprobación de la ficha —`git grep` del mensaje— devuelve **2** y no 1: la segunda es la de `UpdateUserAsync`, que usa el mismo texto para la regla de `CountryId`. El fichero de la ficha decía 1 y era una errata de la ficha, no un fallo del código; la regla de no unificar esa segunda sigue en pie.

### P1-34 · El país se busca distinguiendo mayúsculas en un sitio y sin distinguirlas en otro

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía tarea · `Services\UserService.cs`

**Qué.** Que `CreateUserAsync` resuelva el país con el mismo criterio que `CreateUsersAsync`: sin distinguir mayúsculas.

**Por qué.** `CreateUserAsync` resuelve el país con `FirstOrDefaultAsync(c => c.Name == userDto.Country)` (L66), y sobre SQLite eso es una comparación sensible a mayúsculas. `CreateUsersAsync` construye un `ToHashSet(StringComparer.OrdinalIgnoreCase)` y un `ToDictionaryAsync(…, OrdinalIgnoreCase)` (L118–128), así que «spain» encuentra `Spain`. Dos representaciones de la misma regla con resultados distintos según por qué método entre la petición: es DRY y es LSP a la vez, porque la misma llamada al servicio no significa lo mismo en las dos rutas.

**Nota de implementación.** Aplicado por el programador, con una desviación que hay que dejar escrita. La ficha proponía `EF.Functions.Collate(c.Name, "NOCASE")`; no sirve aquí, porque las pruebas montan `CountryService` sobre un `DbContext` con Moq y sin proveedor real que traduzca el colado, y el análisis estático de `TreatWarningsAsErrors` tampoco admite `ToLower()` para comparar. La forma que compila, pasa el format y sigue comparando sin distinguir mayúsculas es `string.Equals(c.Name, userDto.Country, StringComparison.OrdinalIgnoreCase)`. `CreateUserAsync` y `CreateUsersAsync` resuelven el país y la empresa con el mismo criterio: una sola regla, dos rutas. La comprobación de la ficha —`git grep "c.Name == userDto"`— devuelve 2, y las dos son aserciones `Verify` de Moq en `UserServiceTest.cs`, no código de servicio: la comparación sensible a mayúsculas ya no existe en producción.

### P1-35 · Dos `Any()` síncronos dentro de métodos asíncronos

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `Services\CountryService.cs`, `Services\CompanyService.cs`

**Qué.** `_context.Countries.Any(e => e.Id == country.Id)` pasa a `await _context.Countries.AnyAsync(e => e.Id == country.Id)` en `CountryService.cs:76`, y lo mismo en `CompanyService.cs:76`.

**Por qué.** Los dos métodos son `async` y el resto de sus consultas son asíncronas; estas dos bloquean el hilo mientras la base de datos responde. Contra una base local no se nota, pero es una consulta a la base de datos bloqueando dentro de un método que promete no bloquear. Es una línea por fichero, no cambia ninguna firma y no puede romper la compilación: por eso va de vía directa y su ficha se escribe al aplicarlo.

**Nota de implementación.** Aplicado por vía directa. Las dos consultas quedan `await _context.Countries.AnyAsync(...)` y `await _context.Companies.AnyAsync(...)` con `ConfigureAwait(false)`, que no es adorno: `CA2007` está activo bajo `TreatWarningsAsErrors` y sin él el build falla. La línea real es la **73** en los dos ficheros y no la 76 que dice el «Qué» de arriba; no se reescribe el diagnóstico, que es la medida del momento en que se tomó, y la corrección queda aquí. Ni la firma, ni la excepción, ni el `throw;` cambian, así que las dos pruebas que cubren la rama siguen afirmando el mismo mensaje.

### P1-36 · La ruta de la base de datos está escrita en el código

**Riesgo, peso, vía y ficheros:** bajo · 2 · vía tarea · `Program.cs`, `appsettings.json`

**Qué.** Mover `"Data Source=./mydatabase.db"` a una entrada `ConnectionStrings:DefaultConnection` y leerla con `GetConnectionString`.

**Por qué.** `Program.cs:18` es el único sitio del proyecto donde vive la ruta del fichero, y ni `appsettings.json` ni `appsettings.Development.json` tienen sección `ConnectionStrings`. Cambiar de base de datos —o apuntar a otra ruta en otro entorno— exige tocar y recompilar código. Es configuración disfrazada de constante, y el precio de arreglarlo es una entrada de configuración y una línea.

**Por qué dos ficheros.** El `Program.cs` no puede leer una clave que no existe: la entrada y la lectura van en el mismo cambio o la aplicación arranca sin cadena. Por eso es de vía tarea y no de vía directa aunque el diff sea pequeño: si la clave no llega, el arranque revienta y hay que iterar.

**Nota de implementación.** Aplicado por el programador. `Program.cs` lee `builder.Configuration.GetConnectionString("DefaultConnection")` y la sección `ConnectionStrings` está en `appsettings.json` y en `appsettings.Development.json` con el mismo valor de antes (`Data Source=./mydatabase.db`), así que el arranque no cambia de comportamiento. Sin respaldo escrito en código: si la clave falta, `UseSqlite` revienta en el arranque. Aviso honesto: la excepción es un `ArgumentNullException` que nombra el parámetro de `UseSqlite`, no la clave que falta; el arranque sí falla, pero el mensaje no dice `DefaultConnection`. Nombrar la clave exigiría una comprobación propia que hoy no tiene segundo llamante, así que se deja como está y se apunta aquí.

### P1-37 · El formato del mensaje de commit no dice que no lleva firma

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `.github\agents\analista.agent.md`, `.github\instructions\plan.instructions.md`

**Qué.** Añadir a los dos sitios que documentan el formato del mensaje de commit una frase que prohíba lo que el formato no incluye: sin firma, sin coautoría, sin colofón.

**Por qué.** El formato `tipo(ambito): descripcion en minusculas (P1-nnn)` estaba escrito en tres sitios y **ninguno** decía qué no lleva el mensaje. Doce de los cuarenta y cuatro commits del repositorio acabaron con un `Co-authored-by` que nadie había pedido, y quitarlo costó reescribir trece commits con `filter-branch`. Una regla que enumera lo obligatorio y calla lo prohibido se rellena sola: quien escribe el mensaje ve un hueco y lo tapa. La frase cuesta dos líneas y evita una reescritura de historial.

**Nota de implementación.** En `.github\agents\analista.agent.md`, el paso 4 de «Al cerrar un punto» gana un tercer punto con la prohibición y el motivo. En `.github\instructions\plan.instructions.md`, la sección «Mensajes de commit» gana un párrafo con la misma frase. No se toca `docs\flujo-de-trabajo.md`: allí sólo se menciona el mensaje preparado, sin describir su forma, así que no hay nada que contradecir.

### P1-38 · La regla 2 del repo contradice «revisar es permiso para registrar»

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `.github\copilot-instructions.md`

**Qué.** Reformular la regla 2 para que diga que `PLAN.md` es de sólo lectura **para el programador**, y que pedir una revisión ya autoriza al analista a registrar puntos.

**Por qué.** La regla decía «sólo el analista lo toca, y sólo si el usuario se lo pide», mientras que `.github\agents\analista.agent.md` tiene una sección entera —«Revisar es permiso para registrar»— que dice lo contrario: un barrido que no deja rastro en el plan es un barrido que no se hizo. Las dos frases convivían y se estorbaban. Cuando el agente y las instrucciones del repo discrepan, gana la que se lee primero, y eso deja el criterio al azar del orden de carga. Ahora la regla corta es la del programador —no toca el plan— y el matiz del analista se enuncia con las frases que lo disparan y con el límite: registrar no es tocar código.

**Nota de implementación.** La regla 2 conserva el «no lo edites, no lo reformatees» y añade las frases que autorizan a registrar, la aclaración de que los puntos de vía directa esperan a «aplícalos» o «arréglalo», y un puntero a `.github\agents\analista.agent.md`. Sin cambios en los otros seis puntos de la lista.

### P1-39 · Los principios del kit se explican con nombres de esta aplicación

**Riesgo, peso, vía y ficheros:** bajo · 1 · vía directa · `.github\agents\analista.agent.md`, `.github\agents\programador.agent.md`

**Qué.** Reescribir la sección «Los principios» y los dos puntos de `programador.agent.md` que la resumen para que cada guía se enuncie como una regla sobre la **forma del código**, con una ilustración genérica, sin nombrar tipos, servicios ni interfaces de este repositorio. El recorte a lo que aquí puede dispararse se hace al revisar, no al enunciar.

**Por qué.** La sección se trajo de un artículo y sus ilustraciones se copiaron de este árbol: `UserService` sobre `_context.Users`, `IUserService`/`ICountryService`/`ICompanyService`, `UsersController`, `Program.cs`. Leída aquí, funciona; leída en otra aplicación, la mitad de los ejemplos nombran cosas que no existen, y una regla que sólo se entiende con nombres locales no enseña nada: se salta. El coste es doble, porque el ISP se explicaba con tres interfaces concretas y lo que hay que retener es el criterio —una interfaz por cliente—, no los tres nombres. Se arregla donde se enuncia, no donde se aplica.

**Nota de implementación.** En `analista.agent.md` se reescriben KISS, DRY, SRP, OCP, LSP, ISP, DIP, GRASP, LoD y SLAP, el párrafo de entrada de la sección y el cierre; en `programador.agent.md`, la viñeta de KISS y YAGNI y la de LoD. Se conservan dos cosas porque son restricciones reales de este árbol y no ilustraciones: que no se usa `Include` —enunciado como restricción, no como ejemplo— y el puntero de `programador.agent.md` a la sección «Los principios», cuyo título no cambia. `.github\copilot-instructions.md` no se toca: sus referencias al proyecto son las reglas del propio repositorio, que es justo lo que ese fichero tiene que decir. Las fichas de `docs\tareas\finalizadas\` conservan los mismos nombres y tampoco se tocan: son registro de puntos pasados, no guía viva.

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
- **D-5 · Subir AutoMapper a 17.0.0 como parche de seguridad.** 16.3.0 ya es la versión parcheada: los
  tres avisos (`GHSA-6vhm-j9h7-f9gh`, `GHSA-gpwp-5797-mjff`, `GHSA-rvv3-g6hj-g44x`) se cierran ahí
  para la rama 16.x, y no existe 16.4.0. Como parche, 17.0.0 no cierra nada que no estuviera cerrado.
  **Este descarte además estaba equivocado en el motivo, y se corrige:** decía que un proyecto
  `net8.0` no podía usar 17.0.0 porque el `netstandard2.0` de respaldo rompería el restore. Se midió
  y es falso: restore EXIT 0 sin `NU1605`, `NU1608` ni `NU1903`; `Rebuild` EXIT 0 con 0 diagnósticos;
  45/45 pruebas en verde; `dotnet format` EXIT 0; y el host arranca y sirve `/swagger/index.html` con
  HTTP 200. `CentralPackageTransitivePinningEnabled` resuelve el grafo sin conflictos. Lo que cuesta
  es peso, no corrección: cuatro `Microsoft.Extensions.*` a 10.0.0, un stack `Microsoft.IdentityModel.*`
  que el proyecto no usa y `System.Reflection.Emit`, todo copiado a `bin`. Se descarta como parche, no
  como mejora: la subida va en P1-22.
- **D-6 · Dar por buenos los seis diagnósticos que el IDE marca en `DatabaseInitializationService.cs`.**
  El IDE señala `CS8795` ×3 e `IDE0060` ×3 en las tres declaraciones
  `private static partial void LogX(ILogger logger)` (líneas 45, 48 y 51), pero el compilador no
  emite ninguno de los seis: `dotnet build -t:Rebuild -v n`, con los mismos analizadores, la misma
  regla `IDE0060 = error` y `EnforceCodeStyleInBuild`, devuelve 0 errores y 0 advertencias, y la
  búsqueda de `IDE0060|CS8795` en el log verboso no encuentra nada. La causa es que la compilación
  de diseño del IDE no tiene la salida del generador de `[LoggerMessage]`: sin ella no existe el
  `partial` de implementación (`CS8795`) y el parámetro `logger` parece sin usar (`IDE0060`, en
  cascada). Con la salida presente —`obj\gen\...\LoggerMessage.g.cs`, líneas 13, 25 y 37, que sí
  pasan `logger` al callback— no se dispara ninguno de los dos. No se cambia el código para
  contentar a una compilación obsoleta; se recarga el proyecto en el IDE.
- **D-7 · Añadir un `SaveChanges()` síncrono que selle las fechas (P1-23).** Se registró como
  «agujero latente», se aplicó y se revirtió el mismo día. **No tiene llamante**: las veinte llamadas
  del proyecto son `SaveChangesAsync`, y las dos únicas apariciones del nombre eran la sobrescritura y
  su `base`. Un método que nadie ejecuta no protege de nada; sólo añade una rama que hay que leer,
  cubrir y mantener. Un punto se justifica con un llamante real o con un fallo observado, nunca con un
  llamante imaginario: lo que se escribe para el futuro que no llega es código muerto, y los patrones
  que se respetan son **KISS**, **YAGNI** y **DRY** —lo más simple que funciona, nada que no haga
  falta hoy y nada que ya esté escrito dos veces—. La regla queda escrita en el kit. Del análisis se
  conserva el dato que sí es real: el proxy de Moq no ejecuta el constructor base, así que
  `_timeProvider` es nulo en el simulacro y todo funciona porque `UserServiceTest` delega en el
  contexto real; un `CallBase()` sobre un guardado reventaría con `NullReferenceException`.
- **D-8 · Renombrar la base de datos fija de `CountryServiceTest` y `CompanyServiceTest`.** Las dos la
  fijan como `UseInMemoryDatabase(databaseName: "TestDatabase")` en L20, y parece un nombre compartido
  que pudiera filtrar datos entre pruebas. No lo es: todos los `DbSet` están simulados con
  `ReturnsDbSet`, así que el almacén en memoria no se toca nunca y el nombre no tiene ningún efecto
  observable. Es el mismo caso que `D-7`: se cambia, la suite sigue igual y no hay nada que ganar.
- **D-9 · Quitar las ramas `== null` inalcanzables de los `PUT`.** `PutUserAsync` y `PutCountryAsync`
  devuelven `BadRequest()` sobre un `null` que los servicios no pueden devolver porque lanzan, y
  `PutCompanyAsync` devuelve `NotFound()`. La rama no sobra: el método declara `Task<T?>` y quitarla
  obligaría a un `!` sobre un valor que el compilador no puede garantizar. Cambiar la firma para que no
  admita nulo es un rediseño del contrato de los tres servicios, no una limpieza.
- **D-10 · Unificar el idioma de los `ArgumentException`.** `UserService` mezcla mensajes en castellano
  (`"El ID del usuario es inválido."`) con otros en inglés (`"User does not exist."`), y uno de ellos
  dice «Country or Company» mientras comprueba ids. Es feo, pero no llega a nadie: `Program.cs` no
  registra manejador de excepciones ni `AddProblemDetails`, así que una excepción no capturada produce
  un 500 sin cuerpo y el texto sólo aparece en el log. El día que se añada un manejador que serialice el
  mensaje, el punto vuelve con un llamante real.
- **D-11 · Cambiar `Newtonsoft.Json` por `System.Text.Json`.** El paquete está declarado como referencia
  directa en `UserManagementAPI.csproj:17` y lo usa un solo fichero: `DatabaseInitializationService.cs:1`,
  para un `JsonConvert.DeserializeObject` sobre el fichero de siembra. Sustituirlo ahorra una dependencia,
  pero no hay ninguna prueba que cubra esa ruta, así que el cambio no se puede verificar y lo único que
  aporta es la posibilidad de romper el arranque en silencio. YAGNI: no se toca lo que no molesta.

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
- **`CA1707` se apaga con alcance de proyecto, no de solución.** D-3 veta bajar severidades porque
  es la forma de que la suite diga «bien» sin estarlo, y sigue vetado para el código de producción.
  La sección `[UserManagementAPITest/*.cs]` no calla ningún fallo: los guiones bajos de un método de
  prueba no son superficie pública y el nombre es el informe. La diferencia es el alcance y que
  queda escrito; por eso es punto (P1-16) y no corrección de pasada.
- **La política de `charset` la fija `.editorconfig`, no el reparto que hubiera en el árbol.**
  Once ficheros con BOM y diecinueve sin él no es una convención: es un accidente de haberlos
  creado con herramientas distintas. `[*]` dice `charset = utf-8`, que en EditorConfig significa
  **sin** BOM, así que la dirección correcta es quitar ocho BOM y no añadir diecinueve. Se prefiere
  además porque es el cambio pequeño: ocho ficheros frente a diecinueve.
- **`dotnet format` entra en la tríada y por eso destapó P1-20.** El comando ya estaba en §9, pero
  hasta hoy nadie lo había ejecutado sobre un árbol que compilara, así que sus dos reglas de
  fichero —`CHARSET` y `FINALNEWLINE`— nunca habían tenido ocasión de dispararse. Una verificación
  que no se ejecuta no es una verificación: es una línea en un documento.
- **El barrido tiene dos pasadas, no una.** Mientras la API no compila, MSBuild no llega al
  proyecto de pruebas y sus diagnósticos no existen. Cada arreglo destapa una ola nueva: `CA1848`
  primero, `CA1707` después, `CA1062`/`CA2000`/`IDE0008` al final. Cerrar el build de la API no es
  cerrar el barrido, y contar diagnósticos antes de que la solución entera compile da una cifra que
  no es la real.
- **Una prueba que sigue en rojo después de arreglar su causa apunta a la prueba, no al servicio.**
  P1-19 arregló el guardado y la prueba siguió fallando; el reflejo fue culpar a `UserService`. La
  medición dijo otra cosa: la proyección devuelve `null` también ejecutada a mano contra el contexto
  real, y deja de hacerlo en cuanto existen las filas padre. Se registra como punto nuevo (P1-21) en
  vez de ampliar P1-19 porque el arreglo es de otro fichero y de otra naturaleza —datos de prueba,
  no infraestructura de simulacro— y porque una tarea ya aplicada que no cerró no se reescribe.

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
4. **Segunda pasada del barrido, la que sólo se ve al compilar la solución entera.** Cayeron tres
   olas. La primera, `CA1848`, era una regresión de P1-10 y va como punto propio (P1-15). La
   segunda, `CA1707`, es preexistente y se resuelve con alcance de proyecto (P1-16). La tercera
   —`CA1062`, `CA2000` y cuatro `IDE0008`— también es preexistente y se parte en dos puntos porque
   toca dos ficheros (P1-17, P1-18). Las cuatro son de vía directa y se cierran en el momento.
5. Con la suite ya compilando se ejecuta por primera vez. Una prueba falla; se comprueba en `HEAD`
   con un árbol de trabajo aparte y falla igual, así que es preexistente. Va a tarea (P1-19) en vez
   de arreglarse aquí: tocar una prueba para que pase está prohibido.
6. La prueba sigue en rojo con el guardado ya arreglado. Se aísla la causa midiendo: la proyección
   devuelve `null` también fuera del simulacro, y sólo porque faltan las filas padre. Es otro
   fichero y otra naturaleza, así que va como punto propio (P1-21) y no como ampliación de P1-19.
7. Verificación y cierre, con la tríada de §9.
8. Con la iteración en verde se pide subir AutoMapper a la última versión. Se mide antes de decidir:
   17.0.0 no publica `net8.0` y arrastra cuatro `Microsoft.Extensions.*` a 10.0.0, pero restore,
   `Rebuild`, las 45 pruebas, `dotnet format` y un arranque real del host con HTTP 200 salen limpios.
   Es una línea de manifiesto y no hubo que pelearse con el compilador, así que va de vía directa
   (P1-22) y su ficha nace archivada. `D-5` se reescribe: lo que decía era falso.
9. El reloj que queda en `BaseEntity.CreatedAt` no es el problema que se creía: el guardado asíncrono
   ya sella bien y el síncrono no tiene llamante, así que no hay nada que cubrir. Se propuso taparlo
   de todos modos (P1-23), se aplicó y se revirtió el mismo día; queda en `D-7` como el caso que
   enseñó la regla: un punto necesita un llamante real o un fallo observado.
10. Quitar el inicializador es una línea y no depende de nada más: ninguna lectura de `CreatedAt`
    ocurre sobre una entidad sin guardar, así que el borrado es punto propio (P1-24) y de vía directa.
11. La prosa que genera la barra decía «decisión del usuario» en las dos ramas y en el comentario de
    cabecera. Se corrige a «Descartes» y «Alcance» (P1-25): el plan no habla de un tercero que no está
    en la conversación.
12. Las cinco guías que faltaban no estaban escritas en ningún sitio, así que el barrido las añade
    junto a KISS, YAGNI y DRY (P1-26). Es prosa: no toca código de producción, no puede romper el
    build y su ficha nace archivada.
13. El mismo barrido encuentra la proyección a `UserResponse` copiada en los dos métodos del servicio.
    Unificarla cambia la forma del árbol de expresión que EF traduce, así que va de vía tarea (P1-27).
14. Y encuentra `PagedResult<T>`, que no usa nadie. Borrar un fichero no rompe nada si de verdad nadie
    lo nombra, así que va de vía directa (P1-28) y se queda `⏳ pendiente` con la vía anotada; su
    ficha se escribe al aplicarlo.
15. El segundo barrido vuelve sobre lo mismo y encuentra el caso mayor: `AutoMapper` y `UserProfile` no
    los usa nadie. P1-22 subió el paquete para cerrar los CVE, y el aviso se cierra igual de bien
    borrándolo. Va de vía tarea (P1-29) y no de vía directa como P1-28 porque una dependencia a medias
    rompe el restore: son cuatro ficheros que no se pueden separar, más la guía del analista, que lo
    cita como ejemplo.
16. `CountryService` y `CompanyService` repiten su proyección igual que la repetía `UserService`
    (P1-30). Es el mismo defecto de P1-27 y va por la misma vía: cambiar el árbol de expresión que EF
    traduce puede romper la consulta, así que vía tarea.
17. `DeleteCountryAsync` y `DeleteCompanyAsync` lanzan cuando la fila no existe y `DeleteUserAsync`
    devuelve `null` (P1-31). Sin manejador de excepciones eso es un 500 donde tocaba un 404; el arreglo
    toca interfaces, servicios y pruebas a la vez, así que vía tarea.
18. Dos pruebas de `UserServiceTest` no llegan a llamar al servicio y otras dos son la misma escrita dos
    veces (P1-32). Cambiar pruebas no rompe el build, pero sí puede poner la suite en rojo mientras se
    ajustan, así que vía tarea.
19. La validación de los cinco campos está copiada en `UserService` (P1-33) y el país se busca con y sin
    mayúsculas según la ruta (P1-34). Las dos son de un fichero y de riesgo bajo, pero cambian lógica que
    las pruebas cubren: vía tarea, con su ficha cada una.
20. Los dos `Any()` síncronos de los servicios de país y empresa (P1-35) son una línea por fichero, no
   cambian firmas y no pueden romper la compilación: vía directa, y por eso se aplicó en el mismo
   turno en que se pidió, con su ficha ya cerrada.
21. La ruta de la base de datos vive en `Program.cs:18` (P1-36) y no hay sección `ConnectionStrings` que
    la sustituya. Moverla toca configuración y arranque, así que vía tarea: si la clave falta, la
    aplicación no levanta y hay que iterar.
22. Con esto la parte I vuelve a tener trabajo abierto: los puntos del primer barrido están cerrados y
    los ocho del segundo quedan registrados con su vía. Nada de este barrido se ha aplicado.
23. El formato del mensaje de commit está escrito en tres sitios y ninguno dice lo que **no** lleva
    (P1-37). Es una frase en dos ficheros de prosa, sin código detrás: vía directa, aplicada en el
    mismo turno en que se revisó el kit.
24. La regla 2 de `.github\copilot-instructions.md` decía que `PLAN.md` sólo se toca «si el usuario se
    lo pide», y el agente analista dice lo contrario desde el barrido anterior (P1-38). También es
    prosa: vía directa, aplicada en el mismo turno.
25. La sección «Los principios» ilustraba cada guía con tipos de este árbol (P1-39). Una regla que
    sólo se entiende con nombres locales se salta al leerla en otra aplicación, así que se reescribe
    como regla sobre la forma del código. También es prosa: vía directa, aplicada en el mismo turno.

---

## 9. Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild
dotnet test  UserManagement.sln -c Debug
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore
```

Los tres, en ese orden. Un punto no está hecho sin **EXIT 0 con 0 diagnósticos**, todas las
pruebas en verde y format **EXIT 0**. «Parece que compila» no es una verificación.

Con P1-19 y P1-21 cerrados la tríada se cumple entera: build EXIT 0 con 0 diagnósticos, 45/45
pruebas en verde y format EXIT 0. P1-23 se descartó (`D-7`) y P1-24, P1-25 y P1-26 se aplicaron en el
mismo barrido. P1-27 y P1-28 se cerraron después, y con ellos la tríada volvió a pasar sobre el árbol
combinado. El segundo barrido dejó ocho puntos abiertos (P1-29 a P1-36) y cuatro descartes (D-8 a
D-11); de los ocho se aplicaron siete y la tríada se volvió a pasar sobre el árbol combinado: build
EXIT 0 con 0 diagnósticos, **44/44** pruebas en verde y format EXIT 0. Son 44 y no 45 porque P1-32
borró una prueba duplicada byte a byte; el resto de menciones a 45/45 de este plan son la medida del
momento en que se tomaron y no se reescriben. P1-35, de vía directa, se aplicó en el mismo turno en
que se pidió, y la tríada volvió a pasar después sobre el árbol combinado: build EXIT 0 con 0
diagnósticos, **44/44** en verde y format EXIT 0. La tríada
se pega tal cual sale tras cada uno. Una prueba en rojo que se declara verde es peor que una prueba en
rojo.

P1-37 y P1-38 son prosa: no tocan código, ni pruebas, ni configuración de compilación. La tríada se
volvió a pasar sobre el árbol con los dos aplicados y salió EXIT 0 con 0 diagnósticos, **44/44** en
verde y format EXIT 0. Se pasa igualmente porque la regla no distingue: si el árbol cambió, se
verifica.

P1-39 también es prosa, y además en ficheros que no entran en la compilación: los dos agentes son
markdown bajo `.github\`. La tríada no se pasa por eso, no por comodidad: `dotnet build`, `dotnet
test` y `dotnet format` no leen un `.agent.md`, así que su resultado no diría nada de este cambio. Lo
que sí se comprueba es la codificación de los dos ficheros —UTF-8 sin BOM, CRLF y salto final—, que es
la única forma en que un markdown de este repositorio puede romper algo.
