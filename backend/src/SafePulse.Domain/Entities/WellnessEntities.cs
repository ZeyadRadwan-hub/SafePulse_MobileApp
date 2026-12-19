using SafePulse.Domain.Enums;

namespace SafePulse.Domain.Entities;

public class DailyRoutine
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public DateOnly Date { get; set; }
    public int WaterCups { get; set; }
    public int WaterTarget { get; set; } = 8;
    public int StepsCount { get; set; }
    public int StepsTarget { get; set; } = 10000;
    public int ActiveMinutes { get; set; }
    public int ActiveTarget { get; set; } = 30;
    public decimal SleepHours { get; set; }
    public bool ReminderEnabled { get; set; } = true;

    public User User { get; set; } = null!;
}

public class MealLog
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public DateOnly Date { get; set; }
    public MealType MealType { get; set; }
    public string TitleAr { get; set; } = string.Empty;
    public string IngredientsAr { get; set; } = string.Empty;
    public TimeOnly ScheduledTime { get; set; }
    public int Calories { get; set; }
    public int ProteinGrams { get; set; }
    public int FiberGrams { get; set; }
    public bool IsCompleted { get; set; }

    public User User { get; set; } = null!;
}

public class RehabExercise
{
    public int Id { get; set; }
    public string Code { get; set; } = string.Empty;
    public RehabCategory Category { get; set; }
    public string TitleAr { get; set; } = string.Empty;
    public string TitleEn { get; set; } = string.Empty;
    public int DurationMinutes { get; set; }
    public string RepsOrSetsLabelAr { get; set; } = string.Empty;
    public string RepsOrSetsLabelEn { get; set; } = string.Empty;
    public int SortOrder { get; set; }

    public ICollection<UserExerciseLog> UserLogs { get; set; } = [];
}

public class UserExerciseLog
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public int ExerciseId { get; set; }
    public DateOnly Date { get; set; }
    public bool IsCompleted { get; set; }
    public bool StarAwarded { get; set; }
    public DateTime? CompletedAtUtc { get; set; }

    public User User { get; set; } = null!;
    public RehabExercise Exercise { get; set; } = null!;
}
