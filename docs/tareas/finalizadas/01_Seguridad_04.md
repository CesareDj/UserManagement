# 01_Seguridad_04 — Manejador global de excepciones con ProblemDetails

**Qué**: capturar las excepciones no controladas y devolverlas como problema RFC 7807, con 400 para
las de validación de negocio y 500 para el resto.
**Por qué**: hoy un `ArgumentException` del servicio —email duplicado, país inexistente, campos
vacíos— sale como 500, y en `Development` la página de excepción enseña la traza y el código al
cliente. El cliente recibe «error del servidor» donde debería recibir «tu petición está mal».
**Dónde**: `UserManagementAPI\Middleware\GlobalExceptionHandler.cs` (nuevo) y
`UserManagementAPI\Program.cs` (usings, registro y tubería).
**Toca**: 2 ficheros: el manejador y su punto de composición. Van juntos porque el segundo no
compila sin el primero.
**Riesgo**: bajo. Cambia el cuerpo de las respuestas de error, no el de las correctas.
**Deshacer**: `git checkout -- UserManagementAPI\Program.cs` y borrar `UserManagementAPI\Middleware`
(lo ejecuta el analista, con orden)

## El cambio

Se implementa `IExceptionHandler`, que es el gancho que .NET 8 ofrece para esto, y se registra con
`AddExceptionHandler` + `UseExceptionHandler`. El middleware va **el primero** de la tubería: así
cubre también lo que ocurre en el resto de middleware.

El detalle de la excepción **no** se devuelve nunca al cliente; sólo se registra en el log. `Detail`
queda a `null` en la respuesta.

`CA1848` está en `error` en `.editorconfig`, así que el registro **no** puede usar
`logger.LogError`/`logger.LogWarning` directos: la clase pasa a `sealed partial` y los mensajes se
escriben como métodos `private static partial` con `[LoggerMessage]`, igual que ya hace
`DatabaseInitializationService` (P1-15).

## Código

`UserManagementAPI\Middleware\GlobalExceptionHandler.cs`, fichero nuevo:

```csharp
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;

namespace UserManagementAPI.Middleware;

public sealed partial class GlobalExceptionHandler(
	IProblemDetailsService problemDetailsService,
	ILogger<GlobalExceptionHandler> logger) : IExceptionHandler
{
	public async ValueTask<bool> TryHandleAsync(HttpContext httpContext, Exception exception, CancellationToken cancellationToken)
	{
		ArgumentNullException.ThrowIfNull(httpContext);
		ArgumentNullException.ThrowIfNull(exception);

		(int statusCode, string title) = exception switch
		{
			ArgumentException => (StatusCodes.Status400BadRequest, "La petición no es válida."),
			_ => (StatusCodes.Status500InternalServerError, "Se ha producido un error interno.")
		};

		if (statusCode == StatusCodes.Status500InternalServerError)
		{
			LogUnhandledException(logger, httpContext.Request.Path, exception);
		}
		else
		{
			LogRejectedRequest(logger, httpContext.Request.Path, exception);
		}

		httpContext.Response.StatusCode = statusCode;

		return await problemDetailsService.TryWriteAsync(new ProblemDetailsContext
		{
			HttpContext = httpContext,
			Exception = exception,
			ProblemDetails = new ProblemDetails
			{
				Status = statusCode,
				Title = title
			}
		}).ConfigureAwait(false);
	}

	[LoggerMessage(EventId = 1, Level = LogLevel.Error, Message = "Excepción no controlada en {Path}.")]
	private static partial void LogUnhandledException(ILogger logger, PathString path, Exception exception);

	[LoggerMessage(EventId = 2, Level = LogLevel.Warning, Message = "Petición rechazada en {Path}.")]
	private static partial void LogRejectedRequest(ILogger logger, PathString path, Exception exception);
}
```

En `UserManagementAPI\Program.cs`, antes:

```csharp
using System.IO.Compression;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.EntityFrameworkCore;
using UserManagementAPI.Data;
using UserManagementAPI.Services;
```

Después:

```csharp
using System.IO.Compression;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.EntityFrameworkCore;
using UserManagementAPI.Data;
using UserManagementAPI.Middleware;
using UserManagementAPI.Services;
```

Antes:

```csharp
// Learn more about configuring Swagger/OpenAPI at https://aka.ms/aspnetcore/swashbuckle
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

WebApplication app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
```

Después:

```csharp
// Learn more about configuring Swagger/OpenAPI at https://aka.ms/aspnetcore/swashbuckle
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<GlobalExceptionHandler>();

WebApplication app = builder.Build();

app.UseExceptionHandler();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Comprobación manual: `POST /Users` con un email ya existente debe responder **400** con
`Content-Type: application/problem+json`, no 500 ni traza.

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
