# 01_Seguridad_01 — Esquema de autenticación por clave de API

**Qué**: añadir un esquema de autenticación que acepta una clave de API en la cabecera `X-Api-Key`.
**Por qué**: hoy la API no identifica a nadie; sin un esquema registrado no hay forma de exigir
credenciales en los controladores.
**Dónde**: `UserManagementAPI\Authentication\ApiKeyAuthenticationOptions.cs` (nuevo) y
`UserManagementAPI\Authentication\ApiKeyAuthenticationHandler.cs` (nuevo).
**Toca**: 2 ficheros nuevos, y van juntos porque el manejador no existe sin sus opciones.
**Riesgo**: bajo. No se toca ningún fichero existente; nada llama todavía a estos tipos.
**Deshacer**: `git checkout -- UserManagementAPI\Authentication` (lo ejecuta el analista, con orden)

## El cambio

Se crea la carpeta `Authentication` con dos tipos. `ApiKeyAuthenticationOptions` guarda el nombre del
esquema, el nombre de la cabecera y la clave esperada. `ApiKeyAuthenticationHandler` compara la
cabecera con la clave configurada y, si coincide, devuelve una identidad con un *claim* de nombre.

Tres decisiones que hay que respetar:

- **Falla cerrado.** Si la clave configurada está vacía, no se autentica a nadie. Un despliegue sin
  clave no arranca «abierto», arranca inaccesible.
- **Sin paquetes nuevos.** `AuthenticationHandler<TOptions>` vive en el marco compartido de
  ASP.NET Core, así que no se toca `Directory.Packages.props`.
- **No hay `HandleChallengeAsync`.** El comportamiento por defecto devuelve 401 sin cuerpo, que es
  lo que se quiere.

## Código

`UserManagementAPI\Authentication\ApiKeyAuthenticationOptions.cs`, fichero nuevo:

```csharp
using Microsoft.AspNetCore.Authentication;

namespace UserManagementAPI.Authentication;

public sealed class ApiKeyAuthenticationOptions : AuthenticationSchemeOptions
{
	public const string DefaultScheme = "ApiKey";
	public const string HeaderName = "X-Api-Key";

	public string ApiKey { get; set; } = string.Empty;
}
```

`UserManagementAPI\Authentication\ApiKeyAuthenticationHandler.cs`, fichero nuevo:

```csharp
using System.Security.Claims;
using System.Text.Encodings.Web;
using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Options;
using Microsoft.Extensions.Primitives;

namespace UserManagementAPI.Authentication;

public sealed class ApiKeyAuthenticationHandler(
	IOptionsMonitor<ApiKeyAuthenticationOptions> options,
	ILoggerFactory logger,
	UrlEncoder encoder) : AuthenticationHandler<ApiKeyAuthenticationOptions>(options, logger, encoder)
{
	protected override Task<AuthenticateResult> HandleAuthenticateAsync()
	{
		if (string.IsNullOrEmpty(Options.ApiKey))
		{
			return Task.FromResult(AuthenticateResult.Fail("No hay ninguna clave de API configurada."));
		}

		if (!Request.Headers.TryGetValue(ApiKeyAuthenticationOptions.HeaderName, out StringValues provided))
		{
			return Task.FromResult(AuthenticateResult.NoResult());
		}

		if (!string.Equals(provided.ToString(), Options.ApiKey, StringComparison.Ordinal))
		{
			return Task.FromResult(AuthenticateResult.Fail("La clave de API no es válida."));
		}

		Claim[] claims = [new Claim(ClaimTypes.Name, "api-client")];
		ClaimsIdentity identity = new(claims, Scheme.Name);
		AuthenticationTicket ticket = new(new ClaimsPrincipal(identity), Scheme.Name);

		return Task.FromResult(AuthenticateResult.Success(ticket));
	}
}
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

El build debe seguir en 0 diagnósticos: ningún tipo existente cambia.

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
