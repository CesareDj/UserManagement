# 01_Seguridad_06 — Crear usuario devuelve el DTO de respuesta

**Qué**: que `POST /Users` responda con `UserResponse` en vez de con la entidad `User`.
**Por qué**: la entidad arrastra los campos de auditoría —`CreatedBy`, `UpdatedBy`, `DeletedBy`,
`DeletedAt`— y las claves ajenas `CountryId` y `CompanyId`. Los `GET` ya ocultan todo eso; el `POST`
es el único sitio por donde se escapa el modelo interno.
**Dónde**: `UserManagementAPI\Controllers\UserController.cs`, método `PostUserAsync`, líneas 27-34.
**Toca**: 1 fichero.
**Riesgo**: bajo. Cambia el cuerpo de una respuesta; el código de estado sigue siendo 201.
**Deshacer**: `git checkout -- UserManagementAPI\Controllers\UserController.cs` (lo ejecuta el analista, con orden)

## El cambio

Después de crear, se vuelve a leer el usuario por id para obtener el `UserResponse` que ya sabe
proyectar los nombres de país y empresa. Cuesta una consulta más en un alta, y a cambio el contrato
del `POST` pasa a ser el mismo que el del `GET`.

Si la relectura no encontrase nada —no debería: se acaba de insertar— se responde con `Problem()`,
que el manejador de excepciones de la subtarea 04 ya convierte en un problema RFC 7807.

## Código

Antes:

```csharp
	// POST: api/Users
	[HttpPost]
	public async Task<ActionResult<User>> PostUserAsync(UserDto userDto)
	{
		User user = await _userService.CreateUserAsync(userDto).ConfigureAwait(false);

		return CreatedAtAction(nameof(GetUserAsync), new { id = user.Id }, user);
	}
```

Después:

```csharp
	// POST: api/Users
	[HttpPost]
	public async Task<ActionResult<UserResponse>> PostUserAsync(UserDto userDto)
	{
		User user = await _userService.CreateUserAsync(userDto).ConfigureAwait(false);

		UserResponse? created = await _userService.GetUserAsync(user.Id).ConfigureAwait(false);

		return created == null
			? (ActionResult<UserResponse>)Problem()
			: (ActionResult<UserResponse>)CreatedAtAction(nameof(GetUserAsync), new { id = created.Id }, created);
	}
```

`using UserManagementAPI.Models;` sigue haciendo falta para el tipo `User`; no se quita.

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Comprobación manual: el `POST /Users` correcto debe devolver 201 y un cuerpo con `countryName` y
`companyName`, sin `createdBy`, `deletedBy` ni `countryId`.

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
