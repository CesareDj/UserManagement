# 01_Seguridad_14 — Declarar la clave de API en Swagger

**Qué**: declarar el esquema de clave de API en el documento OpenAPI, para que Swagger UI muestre el
botón **Authorize** y envíe la cabecera `X-Api-Key` en las peticiones de prueba.
**Por qué**: sin el esquema declarado, Swagger UI no ofrece ningún sitio donde poner la clave, así
que todas las operaciones desde la página devuelven **401** y no hay forma de probar la API a mano.
La seguridad funcionaba; lo que faltaba era la forma de usarla desde la interfaz.
**Dónde**: `UserManagementAPI\Program.cs`, registro de `AddSwaggerGen`.
**Toca**: 1 fichero.
**Riesgo**: bajo. Sólo cambia el documento OpenAPI y la interfaz de Swagger; no toca el pipeline ni
la autenticación.
**Deshacer**: `git checkout -- UserManagementAPI\Program.cs`

## El cambio

Se añaden dos cosas al generador de Swagger:

- `AddSecurityDefinition` con el mismo nombre de esquema que usa la autenticación
  (`ApiKeyAuthenticationOptions.DefaultScheme`) y el mismo nombre de cabecera
  (`ApiKeyAuthenticationOptions.HeaderName`). Se leen de las constantes para que no haya dos sitios
  donde cambiar el nombre de la cabecera.
- `AddSecurityRequirement` como requisito **global**: los tres controladores llevan `[Authorize]` a
  nivel de clase, así que no hay ninguna operación anónima y no hace falta repetirlo por acción.

Swagger UI pasa a mostrar un candado por operación y el botón **Authorize** arriba a la derecha. La
clave se introduce una vez y el resto de llamadas la llevan.

No se documenta el `401` en cada operación ni se añade `[ProducesResponseType]`: es cosmético y no
cambia lo que se puede probar.

## Código

Antes:

```csharp
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
```

Después:

```csharp
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
	options.AddSecurityDefinition(ApiKeyAuthenticationOptions.DefaultScheme, new OpenApiSecurityScheme
	{
		Name = ApiKeyAuthenticationOptions.HeaderName,
		In = ParameterLocation.Header,
		Type = SecuritySchemeType.ApiKey,
		Description = "Clave de API que se envía en la cabecera X-Api-Key."
	});

	options.AddSecurityRequirement(new OpenApiSecurityRequirement
	{
		{
			new OpenApiSecurityScheme
			{
				Reference = new OpenApiReference
				{
					Type = ReferenceType.SecurityScheme,
					Id = ApiKeyAuthenticationOptions.DefaultScheme
				}
			},
			Array.Empty<string>()
		}
	});
});
```

Y el `using Microsoft.OpenApi.Models;` correspondiente. Swashbuckle 6.6.2, ya referenciado: no se
añade ningún paquete.

## Cómo se prueba

1. `dotnet run --project UserManagementAPI` y abrir `http://localhost:5018/swagger`.
2. Pulsar **Authorize**, pegar la clave de la subtarea 11 y aceptar.
3. **Execute** en cualquier operación: responde 200.

La clave de esta máquina es `4dd9384ba05e0c7230d9dd29d98e6cfe`. Sin autorizar, sigue devolviendo 401,
que es lo correcto.

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> 44 en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Comprobado sobre el `swagger.json` servido:

```
components.securitySchemes.ApiKey  -> { type: apiKey, name: X-Api-Key, in: header }
security (global)                  -> [ ApiKey: [] ]
GET /swagger/index.html            -> 200
GET /Users sin clave               -> 401
GET /Users con clave               -> 200
```
