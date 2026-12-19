using SafePulse.Application.Labs;

namespace SafePulse.Application.Abstractions;

public interface IFileStorageService
{
    Task<string> SaveAsync(Stream content, string extension, CancellationToken cancellationToken = default);
    Task<Stream?> OpenReadAsync(string storageKey, CancellationToken cancellationToken = default);
}

public interface ILabParserService
{
    Task<ParsedLabResult> ParseAsync(string originalFileName, string? requestedLabName, string? requestedTitle, CancellationToken cancellationToken = default);
}

public interface IPushNotificationService
{
    Task SendAsync(Guid userId, string title, string body, CancellationToken cancellationToken = default);
}
