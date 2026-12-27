# 01_Seguridad_02 — Registrar autenticación y autorización en el arranque

**Qué**: dar de alta el esquema de clave de API y el servicio de autorización, y colocar
`UseAuthentication()` delante de `UseAuthorization()`.
**Por qué**: `app.UseAuthorization()` sin esquema registrado no protege nada; hasta que el
middleware de autenticación no corre, el `[Authorize]` de la subtarea 03 no tiene quién le diga si la
petición está autenticada.
**Dónde**: `UserManagementAPI\Program.cs`, líneas 8-10 (usings y primer servicio) y 63-73 (tubería).
**Toca**: 1 fichero.
**Riesgo**: medio. La API deja de responder sin clave en cuanto se aplique la subtarea 03.
**Deshacer**: `git checkout -- UserManagementAPI\Program.cs` (lo ejecuta el analista, con orden)

## El cambio

Se registra el esquema leyendo la clave de la configuración (`Authentication:ApiKey`). No se escribe
la clave en `appsettings.json`: se pasa por variable de entorno `Authentication__ApiKey` o por
`dotnet user-secrets`. Si la clave falta, el manejador rechaza todas las peticiones —falla cerrado—,
que es el comportamiento correcto.

`UseAuthentication()` va **antes** de `UseAuthorization()`; al revés no autentica a nadie.

## Código

Antes:

```csharp
using System.IO.Compression;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.EntityFrameworkCore;
using UserManagementAPI.Data;
using UserManagementAPI.Services;

WebApplicationBuilder builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton(TimeProvider.System);
```

Después:

```csharp
using System.IO.Compression;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.EntityFrameworkCore;
using UserManagementAPI.Authentication;
using UserManagementAPI.Data;
using UserManagementAPI.Services;

WebApplicationBuilder builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton(TimeProvider.System);

builder.Services.AddAuthentication(ApiKeyAuthenticationOptions.DefaultScheme)
	.AddScheme<ApiKeyAuthenticationOptions, ApiKeyAuthenticationHandler>(
		ApiKeyAuthenticationOptions.DefaultScheme,
		options => options.ApiKey = builder.Configuration["Authentication:ApiKey"] ?? string.Empty);

builder.Services.AddAuthorization();
```

Antes:

```csharp
app.UseHttpsRedirection();

app.UseAuthorization();

app.MapControllers();
```

Después:

```csharp
app.UseHttpsRedirection();

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Con la subtarea 03 sin aplicar, la API sigue respondiendo igual: aquí sólo se registra el esquema.

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
