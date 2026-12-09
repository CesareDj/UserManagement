using Newtonsoft.Json;
using UserManagementAPI.DTOs;

namespace UserManagementAPI.Services;

public sealed partial class DatabaseInitializationService(IUserService userService, IWebHostEnvironment env, ILogger<DatabaseInitializationService> logger) : IDatabaseInitializationService
{
    private readonly IUserService _userService = userService;
    private readonly IWebHostEnvironment _env = env;
    private readonly ILogger<DatabaseInitializationService> _logger = logger;

    async Task IDatabaseInitializationService.InitializeAsync()
    {
        string jsonFilePath = Path.Combine(_env.ContentRootPath, "Data", "Users.json");

        if (File.Exists(jsonFilePath))
        {
            bool anyUserExists = await _userService.AnyUserExistsAsync().ConfigureAwait(false);

            if (!anyUserExists)
            {
                List<UserDto> users = JsonConvert.DeserializeObject<List<UserDto>>(await File.ReadAllTextAsync(jsonFilePath).ConfigureAwait(false)) ?? [];

                if (users.Count > 0)
                {
                    _ = await _userService.CreateUsersAsync(users).ConfigureAwait(false);
                }
                else
                {
                    LogUsersFileUnreadable(_logger);
                }
            }
            else
            {
                LogUsersAlreadyExist(_logger);
            }
        }
        else
        {
            LogUsersFileNotFound(_logger);
        }
    }

    [LoggerMessage(EventId = 1, Level = LogLevel.Warning, Message = "El contenido del archivo Users.json no se pudo deserializar a una lista de UserDto o está vacío.")]
    private static partial void LogUsersFileUnreadable(ILogger logger);

    [LoggerMessage(EventId = 2, Level = LogLevel.Warning, Message = "Ya existen usuarios en la base de datos. No se inicializarán datos.")]
    private static partial void LogUsersAlreadyExist(ILogger logger);

    [LoggerMessage(EventId = 3, Level = LogLevel.Warning, Message = "No se pudo encontrar el archivo Users.json en la carpeta Data.")]
    private static partial void LogUsersFileNotFound(ILogger logger);
}
