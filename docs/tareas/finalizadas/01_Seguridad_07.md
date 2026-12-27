# 01_Seguridad_07 — Ignorar los campos de auditoría que llegan del cliente

**Qué**: al insertar una entidad, `SaveChangesAsync` pone a `null` los campos de auditoría que no
son de alta, en vez de respetar lo que venga en el cuerpo de la petición.
**Por qué**: `POST /Companies` y `POST /Countries` enlazan la entidad de dominio completa, así que el
cliente podía crear una empresa o un país ya marcados como borrados (`DeletedAt`, `DeletedBy`) o con
un rastro de modificación inventado (`UpdatedAt`, `UpdatedBy`). Como las lecturas tampoco filtraban
por `DeletedAt` —subtarea 05—, ese registro nacía invisible para el borrado y visible para todo lo
demás.
**Dónde**: `UserManagementAPI\Data\UserManagementDbContext.cs`, método `SaveChangesAsync`, líneas 38-48.
**Toca**: 1 fichero.
**Riesgo**: bajo.
**Deshacer**: `git checkout -- UserManagementAPI\Data\UserManagementDbContext.cs` (lo ejecuta el analista, con orden)

## El cambio

El bucle que ya normalizaba `CreatedAt` y `CreatedBy` en las entidades nuevas normaliza también los
cuatro campos que sólo tienen sentido en una entidad que ya existía. La regla queda en un único
sitio y vale para cualquier entidad que herede de `BaseEntity`, sin tocar los servicios ni los
controladores.

`Id` se deja fuera a propósito: forzarlo a cero altera el alta por lotes y las pruebas que siembran
con id explícito, y fijarlo desde el cliente sólo provoca un 500 al colisionar, sin dar privilegios.
Queda anotado en «Descartado» del plan.

## Código

Antes:

```csharp
		foreach (EntityEntry? entry in ChangeTracker.Entries().Where(e => e.State == EntityState.Added))
		{
			if (entry.Entity is BaseEntity entity)
			{
				entity.CreatedAt = currentTime;
				entity.CreatedBy = "System";
			}
		}
```

Después:

```csharp
		foreach (EntityEntry? entry in ChangeTracker.Entries().Where(e => e.State == EntityState.Added))
		{
			if (entry.Entity is BaseEntity entity)
			{
				entity.CreatedAt = currentTime;
				entity.CreatedBy = "System";
				entity.UpdatedAt = null;
				entity.UpdatedBy = null;
				entity.DeletedAt = null;
				entity.DeletedBy = null;
			}
		}
```

## Verificación

```
dotnet build UserManagement.sln -c Debug -t:Rebuild      -> EXIT 0, 0 diagnósticos
dotnet test  UserManagement.sln -c Debug                 -> 44 superadas, 0 con error
dotnet format UserManagement.sln --verify-no-changes --severity warn --no-restore  -> EXIT 0
```
