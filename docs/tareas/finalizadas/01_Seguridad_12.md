# 01_Seguridad_12 — Comparación traducible al dar de alta un usuario

**Qué**: sustituir el `string.Equals(..., StringComparison.OrdinalIgnoreCase)` de `CreateUserAsync`
por una igualdad que el proveedor de SQLite sepa traducir.
**Por qué**: EF Core **no traduce** la sobrecarga de `string.Equals` con `StringComparison`. Al
ejecutar `POST /Users` contra SQLite lanzaba
`InvalidOperationException: could not be translated`, que el manejador de la subtarea 04 convertía
en un 500. El alta de usuario nunca funcionó en la API real.
**Dónde**: `UserManagementAPI\Services\UserService.cs`, `CreateUserAsync`, las dos búsquedas de país y
empresa.
**Toca**: 1 fichero.
**Riesgo**: bajo. Cambia el criterio de coincidencia de «sin distinguir mayúsculas» a «exacto».
**Deshacer**: `git checkout -- UserManagementAPI\Services\UserService.cs`

## El cambio

El fallo no lo detectaban las pruebas porque usan el proveedor **InMemory**, que evalúa la consulta
en memoria y acepta `StringComparison` sin problema. Sólo el proveedor relacional falla. Es una
divergencia clásica entre los dos proveedores.

De las alternativas, se elige la igualdad simple:

- `.ToLower()` / `.ToUpper()` están vetados por `CA1308` y `CA1862`, ambos en `error`.
- `EF.Functions.Collate(..., "NOCASE")` sólo existe en el proveedor relacional: rompería las pruebas,
  que montan el `DbSet` con Moq.
- Cargar la tabla y comparar en memoria sobra para una tabla de referencia.

La coincidencia pasa a ser exacta, igual que la que ya hace de hecho `CreateUsersAsync`, que resuelve
con `uniqueCountryNames.Contains(c.Name)` y en SQLite compara con colocación binaria. No se pierde
comportamiento: el anterior nunca llegó a ejecutarse.

## Código

Antes:

```csharp
		Country? country = await _context.Countries
			.FirstOrDefaultAsync(c => string.Equals(c.Name, userDto.Country, StringComparison.OrdinalIgnoreCase))
			.ConfigureAwait(false);
```

Después:

```csharp
		Country? country = await _context.Countries
			.FirstOrDefaultAsync(c => c.Name == userDto.Country)
			.ConfigureAwait(false);
```

Y lo mismo con `Companies` y `userDto.Company`.

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> 44 en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Con esto desaparece el `InvalidOperationException` de traducción. El alta seguía devolviendo 500 por
dos defectos más, que se cierran en la subtarea 13.
