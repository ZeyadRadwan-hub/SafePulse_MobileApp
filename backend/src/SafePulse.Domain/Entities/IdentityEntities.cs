namespace SafePulse.Domain.Entities;

public class User
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public int? Age { get; set; }
    public DateOnly? DateOfBirth { get; set; }
    public string? BloodType { get; set; }
    public string? LastDonationDate { get; set; }
    public string PreferredLanguage { get; set; } = "ar";
    public string CarePlanTier { get; set; } = "خطة الرعاية الأساسية";
    public int MotivationalStars { get; set; }
    public bool OnboardingCompleted { get; set; }
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;

    public ICollection<RefreshToken> RefreshTokens { get; set; } = [];
    public ICollection<UserChronicCondition> ChronicConditions { get; set; } = [];
    public ICollection<SymptomLog> SymptomLogs { get; set; } = [];
    public ICollection<RiskAlert> RiskAlerts { get; set; } = [];
    public ICollection<Medication> Medications { get; set; } = [];
    public ICollection<MedicationDoseLog> MedicationDoseLogs { get; set; } = [];
    public ICollection<Appointment> Appointments { get; set; } = [];
    public ICollection<LabReport> LabReports { get; set; } = [];
    public ICollection<DailyRoutine> DailyRoutines { get; set; } = [];
    public ICollection<MealLog> MealLogs { get; set; } = [];
    public ICollection<UserExerciseLog> ExerciseLogs { get; set; } = [];
}

public class RefreshToken
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public string TokenHash { get; set; } = string.Empty;
    public DateTime ExpiresAtUtc { get; set; }
    public DateTime? RevokedAtUtc { get; set; }
    public string? DeviceInfo { get; set; }
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;

    public User User { get; set; } = null!;

    public bool IsActive => RevokedAtUtc is null && ExpiresAtUtc > DateTime.UtcNow;
}

public class ChronicCondition
{
    public int Id { get; set; }
    public string Code { get; set; } = string.Empty;
    public string NameAr { get; set; } = string.Empty;
    public string NameEn { get; set; } = string.Empty;

    public ICollection<UserChronicCondition> UserConditions { get; set; } = [];
}

public class UserChronicCondition
{
    public Guid UserId { get; set; }
    public int ChronicConditionId { get; set; }
    public DateTime AddedAtUtc { get; set; } = DateTime.UtcNow;

    public User User { get; set; } = null!;
    public ChronicCondition ChronicCondition { get; set; } = null!;
}
