# 01_Seguridad_05 — Ignorar los registros borrados en los tres servicios

**Qué**: que las consultas de lectura y escritura de `UserService`, `CountryService` y
`CompanyService` no vean los registros con `DeletedAt` informado.
**Por qué**: el borrado de la aplicación es lógico —`SaveChangesAsync` marca `DeletedAt` en vez de
eliminar la fila— pero ninguna consulta mira esa columna. Un usuario «borrado» sigue saliendo en los
listados, se puede recuperar por id y se puede modificar con un `PUT`: la baja no surte efecto.
**Dónde**: `UserManagementAPI\Services\UserService.cs`, `CountryService.cs` y `CompanyService.cs`,
en los métodos `Get*Async`, `Update*Async` y `Delete*Async`.
**Toca**: 3 ficheros. Es el mismo cambio repetido en cada servicio y va junto para que la regla no
quede a medias en uno de ellos.
**Riesgo**: medio. Cambia lo que devuelven los `GET` y hace que borrar dos veces responda 404.
**Deshacer**: `git checkout -- UserManagementAPI\Services` (lo ejecuta el analista, con orden)

## El cambio

Se filtra de forma explícita en cada consulta, no con un filtro global de EF. Un
`HasQueryFilter` en el `DbContext` se aplicaría también a las entidades unidas por navegación y
dejaría vacío el nombre del país de todos los usuarios en cuanto se borrase ese país. El filtro
explícito evita ese efecto y mantiene la proyección actual.

Dos detalles:

- Las lecturas añaden `DeletedAt == null` a la condición que ya tienen.
- Las escrituras siguen usando `FindAsync` y comprueban `DeletedAt` después: si el registro está
  borrado se trata como inexistente, igual que si no estuviera. Así, actualizar o borrar algo ya
  borrado responde «no existe» en vez de resucitarlo.

Las escrituras **no** pueden pasar a `FirstOrDefaultAsync`, que era la idea inicial: los dobles de
prueba (`Mock<DbSet<T>>` de Moq) sólo tienen *stub* de `FindAsync`, y cualquier consulta que salga por
`IQueryable.Provider` lanza `NotSupportedException`. Cambiarlo rompía once pruebas por una limitación
del doble, no por comportamiento. `FindAsync` más la comprobación explícita cumple la misma regla sin
tocar las pruebas.

`CreateUserAsync` y `CreateUsersAsync` no se tocan: comprobar el email contra los usuarios borrados
es lo que permite dar de alta de nuevo a alguien que se fue.

## Código

`UserService.cs`, antes:

```csharp
	public IAsyncEnumerable<UserResponse> GetUsersAsync()
	{
		return _context.Users
			.AsNoTracking()
			.OrderBy(u => u.Id)
			.Select(ToResponse)
			.AsAsyncEnumerable();
	}

	public async Task<UserResponse?> GetUserAsync(int id)
	{
		return await _context.Users
			.AsNoTracking()
			.Where(u => u.Id == id)
			.Select(ToResponse)
			.FirstOrDefaultAsync().ConfigureAwait(false);
	}
```

Después:

```csharp
	public IAsyncEnumerable<UserResponse> GetUsersAsync()
	{
		return _context.Users
			.AsNoTracking()
			.Where(u => u.DeletedAt == null)
			.OrderBy(u => u.Id)
			.Select(ToResponse)
			.AsAsyncEnumerable();
	}

	public async Task<UserResponse?> GetUserAsync(int id)
	{
		return await _context.Users
			.AsNoTracking()
			.Where(u => u.Id == id && u.DeletedAt == null)
			.Select(ToResponse)
			.FirstOrDefaultAsync().ConfigureAwait(false);
	}
```

`UserService.cs`, antes:

```csharp
		User existingUser = await _context.Users.FindAsync(user.Id).ConfigureAwait(false) ?? throw new ArgumentException("User does not exist.");
```

Después:

```csharp
		User? existingUser = await _context.Users.FindAsync(user.Id).ConfigureAwait(false);

		if (existingUser == null || existingUser.DeletedAt != null)
		{
			throw new ArgumentException("User does not exist.");
		}
```

`UserService.cs`, antes:

```csharp
		User? user = await _context.Users.FindAsync(id).ConfigureAwait(false);

		if (user == null)
		{
			return null;
		}
```

Después:

```csharp
		User? user = await _context.Users.FindAsync(id).ConfigureAwait(false);

		if (user == null || user.DeletedAt != null)
		{
			return null;
		}
```

En `CountryService.cs` y `CompanyService.cs` el patrón es idéntico, cambiando `u` por `c` y
`Users` por `Countries` o `Companies`. Los cuatro puntos de cada fichero son:

```csharp
// lectura de la lista
		return _context.Countries
			.AsNoTracking()
			.Where(c => c.DeletedAt == null)
			.OrderBy(c => c.Id)
			.Select(ToResponse)
			.AsAsyncEnumerable();

// lectura por id
			.Where(c => c.Id == id && c.DeletedAt == null)

// update
		Country? existingCountry = await _context.Countries.FindAsync(country.Id).ConfigureAwait(false);

		if (existingCountry == null || existingCountry.DeletedAt != null)
		{
			throw new ArgumentException($"No country with ID {country.Id} exists.");
		}

// delete
		Country? country = await _context.Countries.FindAsync(id).ConfigureAwait(false);

		if (country == null || country.DeletedAt != null)
		{
			return null;
		}
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Las 44 pruebas existentes siguen en verde: ninguna da de alta una entidad con `DeletedAt`
informado, así que los filtros no les quitan datos.

Si alguna prueba de `Delete*` falla porque esperaba encontrar el registro después de borrarlo, **no
se cambia la prueba**: se para y se reporta, porque significa que el borrado no estaba funcionando.

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
