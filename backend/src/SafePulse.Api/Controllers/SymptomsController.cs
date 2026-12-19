using System.Text.Json;
using FluentValidation;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Api.Extensions;
using SafePulse.Application.Abstractions;
using SafePulse.Application.Common;
using SafePulse.Application.Labs;
using SafePulse.Application.Symptoms;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Route("api/v1/symptoms")]
[Authorize]
public sealed class SymptomsController(
    SafePulseDbContext dbContext,
    ITriageService triageService,
    IFileStorageService fileStorageService) : ControllerBase
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<SymptomLogDto>>> GetAll(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var logs = await dbContext.SymptomLogs
            .AsNoTracking()
            .Where(s => s.UserId == userId)
            .OrderByDescending(s => s.CreatedAtUtc)
            .ToListAsync(cancellationToken);

        return Ok(logs.Select(MapDto).ToList());
    }

    [HttpPost]
    public async Task<ActionResult<SymptomLogDto>> Create(
        [FromBody] CreateSymptomRequest request,
        [FromServices] IValidator<CreateSymptomRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var dto = await CreateSymptomCoreAsync(
            User.GetUserId(),
            request.Description,
            request.SelectedTags ?? [],
            request.DurationCode,
            request.SeverityLevel,
            audioStorageKey: null,
            cancellationToken);

        return StatusCode(StatusCodes.Status201Created, dto);
    }

    [HttpPost("voice")]
    [RequestSizeLimit(FileValidationHelper.MaxUploadBytes + 1024 * 64)]
    [Consumes("multipart/form-data")]
    public async Task<ActionResult<SymptomLogDto>> CreateVoice(
        [FromForm] IFormFile audio,
        [FromForm] string? description,
        [FromForm] string? selectedTagsJson,
        [FromForm] string? durationCode,
        [FromForm] SeverityLevel severityLevel = SeverityLevel.Mild,
        CancellationToken cancellationToken = default)
    {
        if (audio is null || audio.Length == 0)
        {
            throw new AppException("An audio file is required.", 400, "audio_required");
        }

        byte[] headerBuffer = new byte[16];
        await using (var readStream = audio.OpenReadStream())
        {
            var readCount = await readStream.ReadAsync(headerBuffer.AsMemory(0, headerBuffer.Length), cancellationToken);
            var validation = FileValidationHelper.ValidateAudioFile(audio.FileName, audio.Length, headerBuffer.AsSpan(0, readCount));
            if (!validation.IsValid)
            {
                throw new AppException(validation.ErrorMessage!, 400, "invalid_audio_file");
            }
        }

        string storageKey;
        await using (var saveStream = audio.OpenReadStream())
        {
            storageKey = await fileStorageService.SaveAsync(saveStream, Path.GetExtension(audio.FileName), cancellationToken);
        }

        var tags = new List<string>();
        if (!string.IsNullOrWhiteSpace(selectedTagsJson))
        {
            try
            {
                tags = JsonSerializer.Deserialize<List<string>>(selectedTagsJson, JsonOptions) ?? [];
            }
            catch (JsonException)
            {
                throw new AppException("selectedTagsJson must be a valid JSON array.", 400, "invalid_tags_json");
            }
        }

        var resolvedDescription = string.IsNullOrWhiteSpace(description)
            ? "تسجيل صوتي للأعراض"
            : description.Trim();

        if (resolvedDescription.Length > 500)
        {
            resolvedDescription = resolvedDescription[..500];
        }

        var dto = await CreateSymptomCoreAsync(
            User.GetUserId(),
            resolvedDescription,
            tags,
            string.IsNullOrWhiteSpace(durationCode) ? "today" : durationCode.Trim(),
            severityLevel,
            storageKey,
            cancellationToken);

        return StatusCode(StatusCodes.Status201Created, dto);
    }

    private async Task<SymptomLogDto> CreateSymptomCoreAsync(
        Guid userId,
        string description,
        IReadOnlyList<string> selectedTags,
        string durationCode,
        SeverityLevel severityLevel,
        string? audioStorageKey,
        CancellationToken cancellationToken)
    {
        var cleanTags = selectedTags
            .Where(t => !string.IsNullOrWhiteSpace(t))
            .Select(t => t.Trim())
            .Distinct()
            .ToList();

        var assessment = triageService.Evaluate(description, cleanTags, durationCode, severityLevel);

        RiskAlert? alert = null;
        if (assessment.ShouldTriggerAlert)
        {
            alert = new RiskAlert
            {
                UserId = userId,
                Source = "SymptomTriage",
                HeartRateBpm = assessment.EstimatedHeartRateBpm,
                ActivitySummary = assessment.AlertActivitySummary,
                DurationMinutes = 10,
                ReasonsJson = JsonSerializer.Serialize(assessment.AlertReasons, JsonOptions),
                Status = RiskAlertStatus.Active,
                CreatedAtUtc = DateTime.UtcNow
            };
            dbContext.RiskAlerts.Add(alert);
        }

        var log = new SymptomLog
        {
            UserId = userId,
            Description = description.Trim(),
            AudioStorageKey = audioStorageKey,
            SelectedTagsJson = JsonSerializer.Serialize(cleanTags, JsonOptions),
            DurationCode = durationCode.Trim(),
            SeverityLevel = severityLevel,
            TriageRiskLevel = assessment.RiskLevel,
            RecommendedSpecialtyAr = assessment.RecommendedSpecialtyAr,
            RecommendedSpecialtyEn = assessment.RecommendedSpecialtyEn,
            TriggeredAlertId = alert?.Id,
            CreatedAtUtc = DateTime.UtcNow
        };

        dbContext.SymptomLogs.Add(log);
        await dbContext.SaveChangesAsync(cancellationToken);

        return MapDto(log, assessment);
    }

    private static SymptomLogDto MapDto(SymptomLog log) =>
        MapDto(log, null);

    private static SymptomLogDto MapDto(SymptomLog log, TriageAssessment? assessment)
    {
        var tags = JsonSerializer.Deserialize<List<string>>(log.SelectedTagsJson, JsonOptions) ?? [];
        var (guidanceAr, guidanceEn) = assessment is not null
            ? (assessment.GuidanceMessageAr, assessment.GuidanceMessageEn)
            : log.TriageRiskLevel switch
            {
                TriageRiskLevel.High => (
                    "الأعراض المسجلة تستدعي تقييماً طبياً عاجلاً. يُرجى التوجه لأقرب طوارئ أو التواصل مع الطبيب فوراً.",
                    "Logged symptoms warrant urgent medical evaluation. Please visit the nearest emergency facility or contact a doctor immediately."),
                TriageRiskLevel.Moderate => (
                    "يُنصح بحجز استشارة طبية للمتابعة خلال أقرب وقت ومراقبة أي تغير في الأعراض.",
                    "Consider scheduling a medical consultation soon and monitor any change in your symptoms."),
                _ => (
                    "أعراض خفيفة؛ استمر في الراحة وشرب الماء وتابع حالتك، واستشر الطبيب إذا استمرت أو ساءت.",
                    "Mild symptoms; rest, stay hydrated, monitor your condition, and consult a doctor if symptoms persist or worsen.")
            };

        return new SymptomLogDto(
            log.Id,
            log.Description,
            tags,
            log.DurationCode,
            log.SeverityLevel.ToString(),
            log.TriageRiskLevel.ToString(),
            log.RecommendedSpecialtyAr,
            log.RecommendedSpecialtyEn,
            guidanceAr,
            guidanceEn,
            MedicalDisclaimers.SymptomCheckerAr,
            MedicalDisclaimers.SymptomCheckerEn,
            log.TriggeredAlertId,
            HasAudio: !string.IsNullOrWhiteSpace(log.AudioStorageKey),
            log.CreatedAtUtc);
    }
}
