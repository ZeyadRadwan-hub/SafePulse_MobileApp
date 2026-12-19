namespace SafePulse.Application.Common;

public class AppException : Exception
{
    public int StatusCode { get; }
    public string ErrorCode { get; }

    public AppException(string message, int statusCode = 400, string errorCode = "bad_request")
        : base(message)
    {
        StatusCode = statusCode;
        ErrorCode = errorCode;
    }
}

public sealed class ConflictException(string message, string errorCode = "conflict")
    : AppException(message, 409, errorCode);

public sealed class UnauthorizedAppException(string message, string errorCode = "unauthorized")
    : AppException(message, 401, errorCode);

public sealed class NotFoundAppException(string message, string errorCode = "not_found")
    : AppException(message, 404, errorCode);
