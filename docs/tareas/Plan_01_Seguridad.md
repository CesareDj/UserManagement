# Plan 01_Seguridad — Auditoría de seguridad de la API

**Descripción**: la API no tiene autenticación, acepta entidades de dominio en los `POST`, no oculta
los registros borrados y devuelve la entidad interna al crear un usuario. Se cierra cada hallazgo de
la auditoría con una subtarea.
**Rama**: feature/01_Seguridad_AuditoriaAPI
**Tipo**: feature

## Subtareas

| #             | Título                                                 | Qué se hizo | Estado | Vía     |
|---------------|--------------------------------------------------------|-------------|--------|---------|
| 01_Seguridad_01 | Esquema de autenticación por clave de API             | `ApiKeyAuthenticationHandler` y sus opciones; clave por cabecera `X-Api-Key`, falla cerrado sin clave | hecha | tarea   |
| 01_Seguridad_02 | Registrar autenticación y autorización en el arranque |             | abierta | tarea   |
| 01_Seguridad_03 | Exigir autenticación en los tres controladores        |             | abierta | tarea   |
| 01_Seguridad_04 | Manejador global de excepciones con ProblemDetails    |             | abierta | tarea   |
| 01_Seguridad_05 | Ignorar los registros borrados en los tres servicios  |             | abierta | tarea   |
| 01_Seguridad_06 | Crear usuario devuelve el DTO de respuesta            |             | abierta | tarea   |
| 01_Seguridad_07 | Ignorar los campos de auditoría que llegan del cliente | `SaveChangesAsync` anula `UpdatedAt`, `UpdatedBy`, `DeletedAt` y `DeletedBy` al insertar | hecha | directa |
| 01_Seguridad_08 | Validar y acotar los campos de alta de usuario        | `UserDto` con `[Required]`, `[EmailAddress]` y `[StringLength]` | hecha | directa |
| 01_Seguridad_09 | Enviar la cabecera HSTS fuera de desarrollo           | `UseHsts()` activo salvo en Development | hecha | directa |
| 01_Seguridad_10 | Que `tools\tareas.ps1` reconozca tareas con guion bajo | `tareas.ps1` acepta guiones bajos en el identificador de tarea | hecha | directa |

## Descartado

- **`AllowedHosts: "*"`.** El valor correcto es el host de despliegue y hoy no se conoce; escribir
  uno inventado rompe el arranque. Se ajusta el día que exista un dominio real.
- **Over-posting del `Id` en `POST /Companies` y `POST /Countries`.** Fijar el `Id` desde el cliente
  no concede privilegios: sólo provoca un 500 cuando el valor ya existe. La corrección de fondo
  —DTOs de entrada en vez de la entidad de dominio— cambia el contrato de la API y hoy no hay ningún
  cliente que lo consuma. Queda como candidata para cuando lo haya.
- **Paginación en los `GET` de lista.** Es riesgo de rendimiento y disponibilidad, no una
  vulnerabilidad: el listado completo exige ya una clave de API válida tras la subtarea 03. Cambiar
  la firma de tres endpoints sin consumidor no compensa; se abre si el volumen lo pide.

## Conflictos de GIT

(vacía)
