using Microsoft.Extensions.Logging;
using SafePulse.Application.Abstractions;
using SafePulse.Application.Labs;

namespace SafePulse.Infrastructure.Services;

/// <summary>
/// Provider-stubbed lab parser returning Al-Nokhba Medical Laboratory sample metrics
/// and explicitly flagging output as DemoParsed (no live OCR is claimed).
/// </summary>
public sealed class DemoMockLabParserService : ILabParserService
{
    public Task<ParsedLabResult> ParseAsync(
        string originalFileName,
        string? requestedLabName,
        string? requestedTitle,
        CancellationToken cancellationToken = default)
    {
        var labName = string.IsNullOrWhiteSpace(requestedLabName)
            ? "مختبر النخبة الطبي"
            : requestedLabName.Trim();

        var title = string.IsNullOrWhiteSpace(requestedTitle)
            ? "تحليل مخبري شامل (استخراج تجريبي)"
            : requestedTitle.Trim();

        var metrics = new List<ParsedLabMetric>
        {
            new("HB", "الهيموغلوبين Hb", "14.2", "g/dL", "13.5 - 17.5", false),
            new("WBC", "كريات الدم WBC", "6.8", "10³/µL", "4.0 - 11.0", false),
            new("PLT", "الصفائح PLT", "250", "10³/µL", "150 - 400", false),
            new("GLU", "جلوكوز صائم Glucose", "92", "mg/dL", "70 - 99", false),
            new("CHOL", "كوليسترول Cholesterol", "178", "mg/dL", "< 200", false)
        };

        return Task.FromResult(new ParsedLabResult(labName, title, metrics, IsDemoParsed: true));
    }
}

/// <summary>
/// Provider-stubbed remote push notification service (FCM/APNs placeholder).
/// Logs notification intent only; never logs sensitive health payloads.
/// </summary>
public sealed class LoggingPushNotificationService(ILogger<LoggingPushNotificationService> logger) : IPushNotificationService
{
    public Task SendAsync(Guid userId, string title, string body, CancellationToken cancellationToken = default)
    {
        logger.LogInformation("Stubbed remote push notification queued for user {UserId}", userId);
        return Task.CompletedTask;
    }
}
