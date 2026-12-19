using FluentValidation;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Api.Extensions;
using SafePulse.Application.Common;
using SafePulse.Application.Medications;
using SafePulse.Application.Wellness;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Authorize]
public sealed class WellnessController(SafePulseDbContext dbContext) : ControllerBase
{
    private const string StorageTipAr = "حافظ على أدويتك في مكان بارد وجاف";
    private const string StorageTipEn = "Keep your medications in a cool, dry place";

    [HttpGet("api/v1/routine/today")]
    public async Task<ActionResult<DailyRoutineDto>> GetTodayRoutine(CancellationToken cancellationToken)
    {
        var routine = await GetOrCreateTodayRoutineAsync(User.GetUserId(), cancellationToken);
        return Ok(MapRoutine(routine));
    }

    [HttpPatch("api/v1/routine/today")]
    public async Task<ActionResult<DailyRoutineDto>> UpdateTodayRoutine(
        [FromBody] UpdateDailyRoutineRequest request,
        [FromServices] IValidator<UpdateDailyRoutineRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var routine = await GetOrCreateTodayRoutineAsync(User.GetUserId(), cancellationToken);

        if (request.WaterCups.HasValue)
        {
            routine.WaterCups = Math.Clamp(request.WaterCups.Value, 0, 30);
        }
        else if (request.WaterDelta.HasValue)
        {
            routine.WaterCups = Math.Clamp(routine.WaterCups + request.WaterDelta.Value, 0, 30);
        }

        if (request.StepsCount.HasValue)
        {
            routine.StepsCount = request.StepsCount.Value;
        }
        if (request.ActiveMinutes.HasValue)
        {
            routine.ActiveMinutes = request.ActiveMinutes.Value;
        }
        if (request.SleepHours.HasValue)
        {
            routine.SleepHours = request.SleepHours.Value;
        }
        if (request.ReminderEnabled.HasValue)
        {
            routine.ReminderEnabled = request.ReminderEnabled.Value;
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        return Ok(MapRoutine(routine));
    }

    [HttpGet("api/v1/meals/today")]
    public async Task<ActionResult<IReadOnlyList<MealLogDto>>> GetTodayMeals(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var today = DateOnly.FromDateTime(DateTime.UtcNow);

        var meals = await dbContext.MealLogs
            .Where(m => m.UserId == userId && m.Date == today)
            .OrderBy(m => m.ScheduledTime)
            .ToListAsync(cancellationToken);

        if (meals.Count == 0)
        {
            meals =
            [
                new MealLog
                {
                    UserId = userId,
                    Date = today,
                    MealType = MealType.Breakfast,
                    TitleAr = "شوفان بالحليب مع بيض مسلوق",
                    IngredientsAr = "شوفان، حليب خالي الدسم، موز، بيضتين مسلوقتين وخضار",
                    ScheduledTime = new TimeOnly(7, 30),
                    Calories = 320,
                    ProteinGrams = 18,
                    FiberGrams = 6,
                    IsCompleted = false
                },
                new MealLog
                {
                    UserId = userId,
                    Date = today,
                    MealType = MealType.Lunch,
                    TitleAr = "صدر دجاج مشوي مع أرز بني",
                    IngredientsAr = "صدر دجاج مشوي، أرز بني، سلطة خضراء وزيت زيتون",
                    ScheduledTime = new TimeOnly(13, 0),
                    Calories = 450,
                    ProteinGrams = 35,
                    FiberGrams = 5,
                    IsCompleted = false
                },
                new MealLog
                {
                    UserId = userId,
                    Date = today,
                    MealType = MealType.Dinner,
                    TitleAr = "شوربة عدس مع سمك سلمون",
                    IngredientsAr = "شوربة عدس خفيفة، قطعة سلمون وسبانخ بالثوم",
                    ScheduledTime = new TimeOnly(20, 0),
                    Calories = 350,
                    ProteinGrams = 28,
                    FiberGrams = 7,
                    IsCompleted = false
                }
            ];

            dbContext.MealLogs.AddRange(meals);
            await dbContext.SaveChangesAsync(cancellationToken);
        }

        return Ok(meals.Select(MapMeal).ToList());
    }

    [HttpPost("api/v1/meals/{id:guid}/toggle")]
    public async Task<ActionResult<MealLogDto>> ToggleMeal(Guid id, CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var meal = await dbContext.MealLogs
            .FirstOrDefaultAsync(m => m.Id == id && m.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Meal log not found.", "meal_not_found");

        meal.IsCompleted = !meal.IsCompleted;
        await dbContext.SaveChangesAsync(cancellationToken);
        return Ok(MapMeal(meal));
    }

    [HttpGet("api/v1/rehab/today")]
    public async Task<ActionResult<TodayRehabResponse>> GetTodayRehab(CancellationToken cancellationToken)
    {
        var response = await BuildTodayRehabAsync(User.GetUserId(), cancellationToken);
        return Ok(response);
    }

    [HttpPost("api/v1/rehab/{exerciseId:int}/toggle")]
    public async Task<ActionResult<ToggleRehabResponse>> ToggleRehabExercise(int exerciseId, CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var exerciseExists = await dbContext.RehabExercises.AnyAsync(e => e.Id == exerciseId, cancellationToken);
        if (!exerciseExists)
        {
            throw new NotFoundAppException("Rehab exercise not found.", "exercise_not_found");
        }

        var user = await dbContext.Users.FirstOrDefaultAsync(u => u.Id == userId, cancellationToken)
            ?? throw new NotFoundAppException("User not found.", "user_not_found");

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var log = await dbContext.UserExerciseLogs
            .FirstOrDefaultAsync(l => l.UserId == userId && l.ExerciseId == exerciseId && l.Date == today, cancellationToken);

        int starsAwarded = 0;

        if (log is null)
        {
            log = new UserExerciseLog
            {
                UserId = userId,
                ExerciseId = exerciseId,
                Date = today,
                IsCompleted = true,
                StarAwarded = true,
                CompletedAtUtc = DateTime.UtcNow
            };
            dbContext.UserExerciseLogs.Add(log);
            user.MotivationalStars += 1;
            user.UpdatedAtUtc = DateTime.UtcNow;
            starsAwarded = 1;
        }
        else
        {
            log.IsCompleted = !log.IsCompleted;
            log.CompletedAtUtc = log.IsCompleted ? DateTime.UtcNow : null;

            // Award star only once per (UserId, ExerciseId, Date) to prevent star farming.
            if (log.IsCompleted && !log.StarAwarded)
            {
                log.StarAwarded = true;
                user.MotivationalStars += 1;
                user.UpdatedAtUtc = DateTime.UtcNow;
                starsAwarded = 1;
            }
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        var rehab = await BuildTodayRehabAsync(userId, cancellationToken);

        return Ok(new ToggleRehabResponse(rehab, user.MotivationalStars, starsAwarded));
    }

    private async Task<DailyRoutine> GetOrCreateTodayRoutineAsync(Guid userId, CancellationToken cancellationToken)
    {
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var routine = await dbContext.DailyRoutines
            .FirstOrDefaultAsync(r => r.UserId == userId && r.Date == today, cancellationToken);

        if (routine is null)
        {
            routine = new DailyRoutine
            {
                UserId = userId,
                Date = today,
                WaterCups = 0,
                WaterTarget = 8,
                StepsCount = 0,
                StepsTarget = 10000,
                ActiveMinutes = 0,
                ActiveTarget = 30,
                SleepHours = 0,
                ReminderEnabled = true
            };
            dbContext.DailyRoutines.Add(routine);
            await dbContext.SaveChangesAsync(cancellationToken);
        }

        return routine;
    }

    private async Task<TodayRehabResponse> BuildTodayRehabAsync(Guid userId, CancellationToken cancellationToken)
    {
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var exercises = await dbContext.RehabExercises
            .AsNoTracking()
            .OrderBy(e => e.SortOrder)
            .ToListAsync(cancellationToken);

        var logsByExerciseId = await dbContext.UserExerciseLogs
            .AsNoTracking()
            .Where(l => l.UserId == userId && l.Date == today)
            .ToDictionaryAsync(l => l.ExerciseId, cancellationToken);

        var items = exercises.Select(e =>
        {
            logsByExerciseId.TryGetValue(e.Id, out var log);
            return new RehabExerciseItemDto(
                e.Id,
                e.Code,
                e.Category.ToString(),
                e.TitleAr,
                e.TitleEn,
                e.DurationMinutes,
                e.RepsOrSetsLabelAr,
                e.RepsOrSetsLabelEn,
                log?.IsCompleted ?? false,
                log?.CompletedAtUtc);
        }).ToList();

        var completedCount = items.Count(i => i.IsCompleted);
        var totalCount = items.Count;
        return new TodayRehabResponse(
            completedCount,
            totalCount,
            AdherenceCalculator.ComputePercent(completedCount, totalCount),
            items);
    }

    private static DailyRoutineDto MapRoutine(DailyRoutine r) =>
        new(
            r.Date,
            r.WaterCups,
            r.WaterTarget,
            r.StepsCount,
            r.StepsTarget,
            r.ActiveMinutes,
            r.ActiveTarget,
            r.SleepHours,
            r.ReminderEnabled,
            StorageTipAr,
            StorageTipEn);

    private static MealLogDto MapMeal(MealLog m) =>
        new(m.Id, m.Date, m.MealType.ToString(), m.TitleAr, m.IngredientsAr, m.ScheduledTime, m.Calories, m.ProteinGrams, m.FiberGrams, m.IsCompleted);
}
