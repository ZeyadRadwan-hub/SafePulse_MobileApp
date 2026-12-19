using FluentValidation;

namespace SafePulse.Application.Medications;

public sealed record MedicationDto(
    Guid Id,
    string Name,
    string DosageNote,
    TimeOnly ScheduledTime,
    int DurationDays,
    int TimesPerDay,
    bool IsActive,
    DateOnly StartDate,
    DateOnly EndDate);

public sealed record CreateMedicationRequest(
    string Name,
    string DosageNote,
    TimeOnly ScheduledTime,
    int DurationDays = 7,
    int TimesPerDay = 1);

public sealed record UpdateMedicationRequest(
    string Name,
    string DosageNote,
    TimeOnly ScheduledTime,
    int DurationDays,
    int TimesPerDay,
    bool IsActive);

public sealed record DoseLogDto(
    Guid Id,
    Guid MedicationId,
    string MedicationName,
    string DosageNote,
    TimeOnly ScheduledTime,
    DateTime ScheduledForUtc,
    string Status,
    DateTime? TakenAtUtc,
    DateTime? SnoozedUntilUtc);

public sealed record TodayDosesResponse(
    int AdherencePercent,
    int TakenCount,
    int TotalCount,
    IReadOnlyList<DoseLogDto> Doses);

public sealed record TakeDoseResponse(
    DoseLogDto Dose,
    int MotivationalStars,
    int StarsAwarded,
    int TodayAdherencePercent);

public sealed record SnoozeDoseRequest(int Minutes = 10);

public sealed record DailyAdherencePointDto(
    DateOnly Date,
    string DayLabelAr,
    string DayLabelEn,
    int TakenCount,
    int TotalCount,
    int AdherencePercent);

public static class AdherenceCalculator
{
    public static int ComputePercent(int takenCount, int totalCount)
    {
        if (totalCount <= 0)
        {
            return 0;
        }
        var clampedTaken = Math.Clamp(takenCount, 0, totalCount);
        return (int)Math.Round(clampedTaken * 100.0 / totalCount, MidpointRounding.AwayFromZero);
    }

    public static IReadOnlyList<TimeOnly> ExpandDailyTimes(TimeOnly firstTime, int timesPerDay)
    {
        var count = Math.Clamp(timesPerDay, 1, 3);
        var intervalHours = count switch
        {
            1 => 0,
            2 => 12,
            _ => 8
        };

        var result = new List<TimeOnly>(count);
        for (int i = 0; i < count; i++)
        {
            result.Add(firstTime.AddHours(i * intervalHours));
        }
        return result;
    }
}

public sealed class CreateMedicationRequestValidator : AbstractValidator<CreateMedicationRequest>
{
    public CreateMedicationRequestValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MaximumLength(150);
        RuleFor(x => x.DosageNote).MaximumLength(250);
        RuleFor(x => x.DurationDays).InclusiveBetween(1, 365);
        RuleFor(x => x.TimesPerDay).InclusiveBetween(1, 3);
    }
}

public sealed class UpdateMedicationRequestValidator : AbstractValidator<UpdateMedicationRequest>
{
    public UpdateMedicationRequestValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MaximumLength(150);
        RuleFor(x => x.DosageNote).MaximumLength(250);
        RuleFor(x => x.DurationDays).InclusiveBetween(1, 365);
        RuleFor(x => x.TimesPerDay).InclusiveBetween(1, 3);
    }
}
