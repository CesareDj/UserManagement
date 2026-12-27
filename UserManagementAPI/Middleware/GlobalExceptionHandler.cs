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
