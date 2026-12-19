using FluentValidation;

namespace SafePulse.Application.Wellness;

public sealed record DailyRoutineDto(
    DateOnly Date,
    int WaterCups,
    int WaterTarget,
    int StepsCount,
    int StepsTarget,
    int ActiveMinutes,
    int ActiveTarget,
    decimal SleepHours,
    bool ReminderEnabled,
    string StorageTipAr,
    string StorageTipEn);

public sealed record UpdateDailyRoutineRequest(
    int? WaterCups = null,
    int? WaterDelta = null,
    int? StepsCount = null,
    int? ActiveMinutes = null,
    decimal? SleepHours = null,
    bool? ReminderEnabled = null);

public sealed record MealLogDto(
    Guid Id,
    DateOnly Date,
    string MealType,
    string TitleAr,
    string IngredientsAr,
    TimeOnly ScheduledTime,
    int Calories,
    int ProteinGrams,
    int FiberGrams,
    bool IsCompleted);

public sealed record RehabExerciseItemDto(
    int ExerciseId,
    string Code,
    string Category,
    string TitleAr,
    string TitleEn,
    int DurationMinutes,
    string RepsOrSetsLabelAr,
    string RepsOrSetsLabelEn,
    bool IsCompleted,
    DateTime? CompletedAtUtc);

public sealed record TodayRehabResponse(
    int CompletedCount,
    int TotalCount,
    int CompletionPercent,
    IReadOnlyList<RehabExerciseItemDto> Exercises);

public sealed record ToggleRehabResponse(
    TodayRehabResponse Rehab,
    int MotivationalStars,
    int StarsAwarded);

public sealed class UpdateDailyRoutineRequestValidator : AbstractValidator<UpdateDailyRoutineRequest>
{
    public UpdateDailyRoutineRequestValidator()
    {
        RuleFor(x => x.WaterCups).InclusiveBetween(0, 30).When(x => x.WaterCups.HasValue);
        RuleFor(x => x.WaterDelta).InclusiveBetween(-10, 10).When(x => x.WaterDelta.HasValue);
        RuleFor(x => x.StepsCount).InclusiveBetween(0, 200_000).When(x => x.StepsCount.HasValue);
        RuleFor(x => x.ActiveMinutes).InclusiveBetween(0, 1440).When(x => x.ActiveMinutes.HasValue);
        RuleFor(x => x.SleepHours).InclusiveBetween(0m, 24m).When(x => x.SleepHours.HasValue);
    }
}
