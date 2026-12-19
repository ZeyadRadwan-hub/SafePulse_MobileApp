using Microsoft.Extensions.Configuration;
using SafePulse.Application.Abstractions;

namespace SafePulse.Infrastructure.Storage;

public sealed class LocalFileStorageService : IFileStorageService
{
    private readonly string _rootDirectory;

    public LocalFileStorageService(IConfiguration configuration)
    {
        var configuredRoot = configuration["Storage:RootPath"] ?? "App_Data/uploads";
        _rootDirectory = Path.GetFullPath(configuredRoot);
        Directory.CreateDirectory(_rootDirectory);
    }

    public async Task<string> SaveAsync(Stream content, string extension, CancellationToken cancellationToken = default)
    {
        var sanitizedExtension = Path.GetExtension(extension).ToLowerInvariant();
        if (string.IsNullOrWhiteSpace(sanitizedExtension) || sanitizedExtension.IndexOfAny(Path.GetInvalidFileNameChars()) >= 0)
        {
            sanitizedExtension = ".bin";
        }

        // Server-generated random StorageKey prevents path traversal or filename collisions.
        var storageKey = $"{Guid.NewGuid():N}{sanitizedExtension}";
        var fullPath = ResolveSafePath(storageKey);

        await using var fileStream = new FileStream(fullPath, FileMode.CreateNew, FileAccess.Write, FileShare.None, 81920, useAsync: true);
        await content.CopyToAsync(fileStream, cancellationToken);

        return storageKey;
    }

    public Task<Stream?> OpenReadAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(storageKey) || storageKey.Contains("..") || storageKey.IndexOfAny(['/', '\\']) >= 0)
        {
            return Task.FromResult<Stream?>(null);
        }

        var fullPath = ResolveSafePath(storageKey);
        if (!File.Exists(fullPath))
        {
            return Task.FromResult<Stream?>(null);
        }

        Stream stream = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.Read, 81920, useAsync: true);
        return Task.FromResult<Stream?>(stream);
    }

    private string ResolveSafePath(string storageKey)
    {
        var combined = Path.GetFullPath(Path.Combine(_rootDirectory, storageKey));
        if (!combined.StartsWith(_rootDirectory, StringComparison.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException("Resolved file path escaped storage root.");
        }
        return combined;
    }
}
