# 01_Seguridad_03 — Exigir autenticación en los tres controladores

**Qué**: poner `[Authorize]` en `UsersController`, `CompaniesController` y `CountriesController`.
**Por qué**: hoy cualquier cliente lee y modifica los datos personales de todos los usuarios sin
credenciales. Es el hallazgo más grave de la auditoría.
**Dónde**: `UserManagementAPI\Controllers\UserController.cs` línea 8,
`UserManagementAPI\Controllers\CompaniesController.cs` línea 8,
`UserManagementAPI\Controllers\CountriesController.cs` línea 8.
**Toca**: 3 ficheros. Es el mismo cambio de dos líneas repetido, y por eso va en una sola subtarea:
partirlo en tres no aporta nada.
**Riesgo**: alto para quien consuma la API: a partir de aquí, sin cabecera `X-Api-Key` válida todo
responde 401. Requiere la subtarea 02 aplicada.
**Deshacer**: `git checkout -- UserManagementAPI\Controllers` (lo ejecuta el analista, con orden)

## El cambio

Se marca el controlador entero, no cada acción: no hay ningún endpoint que deba quedar anónimo, así
que `[Authorize]` a nivel de clase es lo que se quiere y evita olvidar uno al añadir acciones.

## Código

Antes, en los tres ficheros:

```csharp
using Microsoft.AspNetCore.Mvc;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;
using UserManagementAPI.Services;

namespace UserManagementAPI.Controllers;

[ApiController]
[Route("[controller]")]
public class UsersController(IUserService userService) : ControllerBase
```

Después, en los tres ficheros:

```csharp
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;
using UserManagementAPI.Services;

namespace UserManagementAPI.Controllers;

[ApiController]
[Authorize]
[Route("[controller]")]
public class UsersController(IUserService userService) : ControllerBase
```

En `CompaniesController` el constructor recibe `ICompanyService` y en `CountriesController`
`ICountryService`; el resto de líneas es idéntico.

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> todas en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Las pruebas existentes llaman a los servicios, no a los controladores, así que siguen en verde. Para
comprobarlo a mano: `curl -i http://localhost:5018/Users` debe dar **401** y
`curl -i -H "X-Api-Key: <clave>" http://localhost:5018/Users` debe dar **200**.

## Si algo no encaja

Para y reporta: fichero, línea exacta, qué esperaba la ficha y qué hay de verdad. No improvises
una solución alternativa.
