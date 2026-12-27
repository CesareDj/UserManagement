# 01_Seguridad_13 — Terminar de arreglar el alta de usuario

**Qué**: corregir los dos defectos que quedaban en `POST /Users` una vez traducible la consulta de la
subtarea 12: la clave ajena a cero cuando hay que crear país o empresa, y la ruta que genera
`CreatedAtAction`.
**Por qué**: con la 12 aplicada, el alta seguía respondiendo 500. Primero por
`SQLite Error 19: FOREIGN KEY constraint failed` y después por
`InvalidOperationException: No route matches the supplied values`. El primer defecto impedía dar de
alta con un país o una empresa que no existieran; el segundo rompía **todas** las altas, incluso con
país y empresa ya existentes.
**Dónde**: `UserManagementAPI\Services\UserService.cs` (`CreateUserAsync`) y
`UserManagementAPI\Program.cs` (registro de controladores).
**Toca**: 2 ficheros.
**Riesgo**: bajo. El alta pasa de 500 a 201.
**Deshacer**: `git checkout -- UserManagementAPI\Services\UserService.cs UserManagementAPI\Program.cs`

## El cambio

**Clave ajena a cero.** `CreateUserAsync` creaba el país o la empresa que faltaban, pero luego
asignaba al usuario `country.Id` / `company.Id`, que en una entidad recién añadida todavía vale `0`
porque aún no se ha insertado. El `INSERT` del usuario salía con `CountryId = 0` y SQLite lo
rechazaba. Asignar las **navegaciones** en vez de las claves deja que EF inserte primero el padre y
resuelva la clave ajena en el mismo `SaveChanges`.

**Ruta del `CreatedAtAction`.** `MvcOptions.SuppressAsyncSuffixInActionNames` vale `true` por
defecto desde ASP.NET Core 3.0: una acción llamada `GetUserAsync` se registra como `GetUser`.
`nameof(GetUserAsync)` devuelve `"GetUserAsync"`, que no corresponde a ninguna acción, y
`CreatedAtAction` falla al generar la ruta. Se pone a `false` para que el nombre registrado coincida
con el del método y `nameof` siga siendo seguro frente a renombrados.

Ninguno de los dos se veía antes porque la consulta de la subtarea 12 lanzaba primero.

## Código

`UserService.cs`, antes:

```csharp
		User user = new()
		{
			Email = userDto.Email!,
			First = userDto.First!,
			Last = userDto.Last!,
			CountryId = country.Id,
			CompanyId = company.Id
		};
```

Después:

```csharp
		User user = new()
		{
			Email = userDto.Email!,
			First = userDto.First!,
			Last = userDto.Last!,
			Country = country,
			Company = company
		};
```

`Program.cs`, antes:

```csharp
builder.Services.AddControllers()
	.AddJsonOptions(options =>
	{
		options.JsonSerializerOptions.ReferenceHandler = System.Text.Json.Serialization.ReferenceHandler.IgnoreCycles;
	});
```

Después:

```csharp
builder.Services.AddControllers(options =>
	{
		options.SuppressAsyncSuffixInActionNames = false;
	})
	.AddJsonOptions(options =>
	{
		options.JsonSerializerOptions.ReferenceHandler = System.Text.Json.Serialization.ReferenceHandler.IgnoreCycles;
	});
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> 44 en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Comprobación manual, con la API arrancada y la clave de la subtarea 11:

```
POST /Users con país y empresa existentes  -> 201
POST /Users con país y empresa nuevos      -> 201
```

En los dos casos el cuerpo trae `countryName` y `companyName`, y **no** trae `createdBy`, `deletedBy`
ni `countryId`: es el `UserResponse` de la subtarea 06, que hasta ahora no se había podido comprobar.
