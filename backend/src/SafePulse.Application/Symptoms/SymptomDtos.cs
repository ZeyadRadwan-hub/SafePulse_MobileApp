using FluentValidation;
using SafePulse.Domain.Enums;

namespace SafePulse.Application.Symptoms;

public sealed record CreateSymptomRequest(
    string Description,
    IReadOnlyList<string>? SelectedTags,
    string DurationCode = "today",
    SeverityLevel SeverityLevel = SeverityLevel.Mild);

public sealed record SymptomLogDto(
    Guid Id,
    string Description,
    IReadOnlyList<string> SelectedTags,
    string DurationCode,
    string SeverityLevel,
    string TriageRiskLevel,
    string RecommendedSpecialtyAr,
    string RecommendedSpecialtyEn,
    string GuidanceMessageAr,
    string GuidanceMessageEn,
    string DisclaimerAr,
    string DisclaimerEn,
    Guid? TriggeredAlertId,
    bool HasAudio,
    DateTime CreatedAtUtc);

public sealed record AlertReasonDto(string TitleAr, string DetailAr, string TitleEn, string DetailEn);

public sealed record RiskAlertDto(
    Guid Id,
    string Source,
    int HeartRateBpm,
    string ActivitySummary,
    int DurationMinutes,
    IReadOnlyList<AlertReasonDto> Reasons,
    string Status,
    string DisclaimerAr,
    string DisclaimerEn,
    string EmergencyNumber,
    DateTime CreatedAtUtc,
    DateTime? ResolvedAtUtc);

public sealed class CreateSymptomRequestValidator : AbstractValidator<CreateSymptomRequest>
{
    public CreateSymptomRequestValidator()
    {
        RuleFor(x => x.Description)
            .NotEmpty()
            .MaximumLength(500);

        RuleFor(x => x.DurationCode)
            .NotEmpty()
            .MaximumLength(40);

        RuleFor(x => x.SeverityLevel)
            .IsInEnum();
    }
}
