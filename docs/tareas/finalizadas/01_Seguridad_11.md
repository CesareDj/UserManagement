# 01_Seguridad_11 — Configurar la clave de API en desarrollo

**Qué**: dar al proyecto un almacén de secretos propio y guardar ahí la clave de API, para que la
autenticación de la subtarea 02 deje de fallar cerrada en desarrollo.
**Por qué**: `Authentication:ApiKey` no estaba en ningún sitio. El manejador de la subtarea 01 rechaza
todas las peticiones si la clave falta, así que la API respondía **401 a todo**, con cabecera y sin
ella. Falla cerrada es lo correcto en producción, pero deja la aplicación inservible en local.
**Dónde**: `UserManagementAPI\UserManagementAPI.csproj` y el almacén de secretos del usuario.
**Toca**: 1 fichero del repositorio. La clave **no** entra en el repositorio.
**Riesgo**: bajo. Sin la clave, la API sigue fallando cerrada; con ella, responde a quien la presente.
**Deshacer**: `git checkout -- UserManagementAPI\UserManagementAPI.csproj` y
`dotnet user-secrets remove "Authentication:ApiKey" --project UserManagementAPI`

## El cambio

Se añade `UserSecretsId` al proyecto, que es lo que hace que `WebApplication.CreateBuilder` cargue
`Microsoft.Extensions.Configuration.UserSecrets` automáticamente en `Development`. El secreto se
guarda en `%APPDATA%\Microsoft\UserSecrets\<id>\secrets.json`, **fuera del árbol de trabajo**: no hay
nada que comitear ni que añadir al `.gitignore`.

No se toca `appsettings.json` ni `launchSettings.json`: la clave no viaja en el repositorio. Tampoco
se añade ningún paquete: `AddUserSecrets` viene en el framework compartido `Microsoft.AspNetCore.App`.

## Código

Antes:

```xml
  <PropertyGroup>
	<TargetFramework>net8.0</TargetFramework>
	<Nullable>enable</Nullable>
	<ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>
```

Después:

```xml
  <PropertyGroup>
	<TargetFramework>net8.0</TargetFramework>
	<Nullable>enable</Nullable>
	<ImplicitUsings>enable</ImplicitUsings>
	<UserSecretsId>6cf472f9-def4-4743-9e8a-9f6512b97623</UserSecretsId>
  </PropertyGroup>
```

Y, una sola vez por máquina:

```
dotnet user-secrets set "Authentication:ApiKey" "<clave>" --project UserManagementAPI
```

En esta máquina quedó con la clave `4dd9384ba05e0c7230d9dd29d98e6cfe`. Un compañero que clone el
repositorio repite ese comando con la clave que le den; el `UserSecretsId` ya viene en el `.csproj`,
así que no hay que tocar nada más.

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> 44 en verde
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```

Comprobación manual con la API arrancada:

```
curl -i http://localhost:5018/Users                              -> 401
curl -i -H "X-Api-Key: incorrecta" http://localhost:5018/Users   -> 401
curl -i -H "X-Api-Key: 4dd9384ba05e0c7230d9dd29d98e6cfe" ...      -> 200
```
