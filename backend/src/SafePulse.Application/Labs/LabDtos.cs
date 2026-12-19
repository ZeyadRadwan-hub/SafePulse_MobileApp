namespace SafePulse.Application.Labs;

public sealed record LabMetricDto(
    Guid Id,
    string TestCode,
    string NameAr,
    string ValueText,
    string Unit,
    string ReferenceRange,
    bool IsAbnormal);

public sealed record LabReportSummaryDto(
    Guid Id,
    string LabName,
    string Title,
    string OriginalFileName,
    string ContentType,
    long FileSizeBytes,
    string Status,
    bool IsDemoParsed,
    DateTime UploadedAtUtc);

public sealed record LabReportDetailDto(
    Guid Id,
    string LabName,
    string Title,
    string OriginalFileName,
    string ContentType,
    long FileSizeBytes,
    string Status,
    bool IsDemoParsed,
    DateTime UploadedAtUtc,
    IReadOnlyList<LabMetricDto> Metrics);

public sealed record ParsedLabMetric(
    string TestCode,
    string NameAr,
    string ValueText,
    string Unit,
    string ReferenceRange,
    bool IsAbnormal);

public sealed record ParsedLabResult(
    string LabName,
    string Title,
    IReadOnlyList<ParsedLabMetric> Metrics,
    bool IsDemoParsed);

public static class FileValidationHelper
{
    public const long MaxUploadBytes = 10 * 1024 * 1024; // 10 MB

    private static readonly Dictionary<string, string> LabExtensionMimeMap = new(StringComparer.OrdinalIgnoreCase)
    {
        [".pdf"] = "application/pdf",
        [".jpg"] = "image/jpeg",
        [".jpeg"] = "image/jpeg",
        [".png"] = "image/png"
    };

    private static readonly Dictionary<string, string> AudioExtensionMimeMap = new(StringComparer.OrdinalIgnoreCase)
    {
        [".m4a"] = "audio/mp4",
        [".wav"] = "audio/wav",
        [".mp3"] = "audio/mpeg",
        [".ogg"] = "audio/ogg",
        [".aac"] = "audio/aac",
        [".webm"] = "audio/webm"
    };

    public static (bool IsValid, string? CanonicalContentType, string? ErrorMessage) ValidateLabFile(
        string fileName,
        long length,
        ReadOnlySpan<byte> headerBytes)
    {
        if (length <= 0 || length > MaxUploadBytes)
        {
            return (false, null, "File size must be between 1 byte and 10 MB.");
        }

        var ext = Path.GetExtension(fileName);
        if (string.IsNullOrWhiteSpace(ext) || !LabExtensionMimeMap.TryGetValue(ext, out var mime))
        {
            return (false, null, "Allowed lab file extensions are .pdf, .jpg, .jpeg, and .png.");
        }

        var matchesMagic = ext.ToLowerInvariant() switch
        {
            ".pdf" => headerBytes.Length >= 5
                && headerBytes[0] == 0x25 // %
                && headerBytes[1] == 0x50 // P
                && headerBytes[2] == 0x44 // D
                && headerBytes[3] == 0x46 // F
                && headerBytes[4] == 0x2D, // -
            ".jpg" or ".jpeg" => headerBytes.Length >= 3
                && headerBytes[0] == 0xFF
                && headerBytes[1] == 0xD8
                && headerBytes[2] == 0xFF,
            ".png" => headerBytes.Length >= 8
                && headerBytes[0] == 0x89
                && headerBytes[1] == 0x50
                && headerBytes[2] == 0x4E
                && headerBytes[3] == 0x47
                && headerBytes[4] == 0x0D
                && headerBytes[5] == 0x0A
                && headerBytes[6] == 0x1A
                && headerBytes[7] == 0x0A,
            _ => false
        };

        return matchesMagic
            ? (true, mime, null)
            : (false, null, "File signature (magic bytes) does not match the declared extension.");
    }

    public static (bool IsValid, string? CanonicalContentType, string? ErrorMessage) ValidateAudioFile(
        string fileName,
        long length,
        ReadOnlySpan<byte> headerBytes)
    {
        if (length <= 0 || length > MaxUploadBytes)
        {
            return (false, null, "Audio file size must be between 1 byte and 10 MB.");
        }

        var ext = Path.GetExtension(fileName);
        if (string.IsNullOrWhiteSpace(ext) || !AudioExtensionMimeMap.TryGetValue(ext, out var mime))
        {
            return (false, null, "Allowed audio file extensions are .m4a, .wav, .mp3, .ogg, .aac, and .webm.");
        }

        var matchesMagic = ext.ToLowerInvariant() switch
        {
            ".wav" => headerBytes.Length >= 12
                && headerBytes[0] == 'R' && headerBytes[1] == 'I' && headerBytes[2] == 'F' && headerBytes[3] == 'F'
                && headerBytes[8] == 'W' && headerBytes[9] == 'A' && headerBytes[10] == 'V' && headerBytes[11] == 'E',
            ".ogg" => headerBytes.Length >= 4
                && headerBytes[0] == 'O' && headerBytes[1] == 'g' && headerBytes[2] == 'g' && headerBytes[3] == 'S',
            ".mp3" => headerBytes.Length >= 3
                && ((headerBytes[0] == 'I' && headerBytes[1] == 'D' && headerBytes[2] == '3')
                    || (headerBytes[0] == 0xFF && (headerBytes[1] & 0xE0) == 0xE0)),
            ".aac" => headerBytes.Length >= 2
                && headerBytes[0] == 0xFF && (headerBytes[1] & 0xF6) == 0xF0,
            ".m4a" => headerBytes.Length >= 8
                && headerBytes[4] == 'f' && headerBytes[5] == 't' && headerBytes[6] == 'y' && headerBytes[7] == 'p',
            ".webm" => headerBytes.Length >= 4
                && headerBytes[0] == 0x1A && headerBytes[1] == 0x45 && headerBytes[2] == 0xDF && headerBytes[3] == 0xA3,
            _ => false
        };

        return matchesMagic
            ? (true, mime, null)
            : (false, null, "Audio file signature does not match the declared extension.");
    }
}
