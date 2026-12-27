# 01_Seguridad_08 — Validar y acotar los campos de alta de usuario

**Qué**: poner validación declarativa al DTO de alta de usuario: campos obligatorios, formato de
email y longitud máxima.
**Por qué**: sin atributos, `[ApiController]` no tiene nada que validar: se podía dar de alta un
usuario sin email, con un email que no es una dirección, o con cadenas de cualquier tamaño. Es la
puerta de entrada de todo el dato que luego se sirve como PII.
**Dónde**: `UserManagementAPI\DTOs\UserDto.cs`, líneas 1-11.
**Toca**: 1 fichero.
**Riesgo**: bajo. Los servicios siguen validando lo mismo; esto añade una barrera antes, en el
borde, y responde 400 en vez de 500.
**Deshacer**: `git checkout -- UserManagementAPI\DTOs\UserDto.cs` (lo ejecuta el analista, con orden)

## El cambio

`[Required]` en los cinco campos que el servicio ya exigía, `[EmailAddress]` en `Email` y
`[StringLength]` con topes razonables: 256 para el email, 100 para nombres y país, 200 para empresa.
Los topes son política de validación, no del dominio, y por eso viven en el DTO y no en la entidad.

No afecta a `DatabaseInitializationService`: el JSON de semilla se deserializa con Newtonsoft, que
no ejecuta atributos de validación, así que los datos de arranque siguen entrando igual.

## Código

Antes:

```csharp
namespace UserManagementAPI.DTOs;

public class UserDto
{
	public int Id { get; set; }
	public string? Email { get; set; }
	public string? First { get; set; }
	public string? Last { get; set; }
	public string? Company { get; set; }
	public DateTime? CreatedAt { get; set; }
	public string? Country { get; set; }
}
```

Después:

```csharp
using System.ComponentModel.DataAnnotations;

namespace UserManagementAPI.DTOs;

public class UserDto
{
	public int Id { get; set; }

	[Required]
	[EmailAddress]
	[StringLength(256)]
	public string? Email { get; set; }

	[Required]
	[StringLength(100)]
	public string? First { get; set; }

	[Required]
	[StringLength(100)]
	public string? Last { get; set; }

	[Required]
	[StringLength(200)]
	public string? Company { get; set; }

	public DateTime? CreatedAt { get; set; }

	[Required]
	[StringLength(100)]
	public string? Country { get; set; }
}
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> 44 superadas, 0 con error
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Las pruebas construyen el DTO directamente y llaman al servicio, sin pasar por MVC, así que la
validación declarativa no las altera.
