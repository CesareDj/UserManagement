# 01_Seguridad_09 — Enviar la cabecera HSTS fuera de desarrollo

**Qué**: activar `UseHsts()` en la tubería, salvo en desarrollo.
**Por qué**: hoy sólo hay `UseHttpsRedirection()`. La redirección llega después de la primera
petición en claro, así que un atacante en la red puede interceptarla antes de que exista la
redirección. HSTS le dice al navegador que hable siempre por HTTPS con ese host.
**Dónde**: `UserManagementAPI\Program.cs`, líneas 65-69.
**Toca**: 1 fichero.
**Riesgo**: bajo.
**Deshacer**: `git checkout -- UserManagementAPI\Program.cs` (lo ejecuta el analista, con orden)

## El cambio

Se envuelve en `if (!app.Environment.IsDevelopment())` a propósito: en local el navegador cachearía
la política para `localhost` y luego ignora los avisos de certificado de desarrollo, lo que obliga a
limpiar el estado del navegador a mano.

`UseHsts()` devuelve `IApplicationBuilder`, y el repo tiene `IDE0058` como error: hay que descartar
el valor con `_ =`, igual que ya se hace con `UseSwagger()`. Sin el descarte, el build falla.

## Código

Antes:

```csharp
app.UseResponseCompression();

app.UseHttpsRedirection();

app.UseAuthorization();
```

Después:

```csharp
app.UseResponseCompression();

if (!app.Environment.IsDevelopment())
{
	_ = app.UseHsts();
}

app.UseHttpsRedirection();

app.UseAuthorization();
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> 44 superadas, 0 con error
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```
