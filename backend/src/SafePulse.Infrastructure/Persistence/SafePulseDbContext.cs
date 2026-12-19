using Microsoft.EntityFrameworkCore;
using SafePulse.Domain.Entities;

namespace SafePulse.Infrastructure.Persistence;

public sealed class SafePulseDbContext(DbContextOptions<SafePulseDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    public DbSet<ChronicCondition> ChronicConditions => Set<ChronicCondition>();
    public DbSet<UserChronicCondition> UserChronicConditions => Set<UserChronicCondition>();
    public DbSet<SymptomLog> SymptomLogs => Set<SymptomLog>();
    public DbSet<RiskAlert> RiskAlerts => Set<RiskAlert>();
    public DbSet<Facility> Facilities => Set<Facility>();
    public DbSet<Medication> Medications => Set<Medication>();
    public DbSet<MedicationDoseLog> MedicationDoseLogs => Set<MedicationDoseLog>();
    public DbSet<Appointment> Appointments => Set<Appointment>();
    public DbSet<LabReport> LabReports => Set<LabReport>();
    public DbSet<LabMetric> LabMetrics => Set<LabMetric>();
    public DbSet<DailyRoutine> DailyRoutines => Set<DailyRoutine>();
    public DbSet<MealLog> MealLogs => Set<MealLog>();
    public DbSet<RehabExercise> RehabExercises => Set<RehabExercise>();
    public DbSet<UserExerciseLog> UserExerciseLogs => Set<UserExerciseLog>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<User>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.FullName).HasMaxLength(150).IsRequired();
            e.Property(x => x.Email).HasMaxLength(256).IsRequired();
            e.HasIndex(x => x.Email).IsUnique();
            e.Property(x => x.PasswordHash).HasMaxLength(512).IsRequired();
            e.Property(x => x.BloodType).HasMaxLength(10);
            e.Property(x => x.LastDonationDate).HasMaxLength(50);
            e.Property(x => x.PreferredLanguage).HasMaxLength(5).IsRequired();
            e.Property(x => x.CarePlanTier).HasMaxLength(100).IsRequired();
        });

        modelBuilder.Entity<RefreshToken>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.TokenHash).HasMaxLength(128).IsRequired();
            e.HasIndex(x => x.TokenHash).IsUnique();
            e.Property(x => x.DeviceInfo).HasMaxLength(200);
            e.HasOne(x => x.User)
                .WithMany(u => u.RefreshTokens)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<ChronicCondition>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Code).HasMaxLength(50).IsRequired();
            e.HasIndex(x => x.Code).IsUnique();
            e.Property(x => x.NameAr).HasMaxLength(100).IsRequired();
            e.Property(x => x.NameEn).HasMaxLength(100).IsRequired();
        });

        modelBuilder.Entity<UserChronicCondition>(e =>
        {
            e.HasKey(x => new { x.UserId, x.ChronicConditionId });
            e.HasOne(x => x.User)
                .WithMany(u => u.ChronicConditions)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.ChronicCondition)
                .WithMany(c => c.UserConditions)
                .HasForeignKey(x => x.ChronicConditionId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<RiskAlert>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Source).HasMaxLength(60).IsRequired();
            e.Property(x => x.ActivitySummary).HasMaxLength(200).IsRequired();
            e.Property(x => x.ReasonsJson).HasMaxLength(4000).IsRequired();
            e.Property(x => x.Status).HasConversion<string>().HasMaxLength(20);
            e.HasIndex(x => new { x.UserId, x.Status, x.CreatedAtUtc });
            e.HasOne(x => x.User)
                .WithMany(u => u.RiskAlerts)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<SymptomLog>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Description).HasMaxLength(500).IsRequired();
            e.Property(x => x.AudioStorageKey).HasMaxLength(300);
            e.Property(x => x.SelectedTagsJson).HasMaxLength(2000).IsRequired();
            e.Property(x => x.DurationCode).HasMaxLength(40).IsRequired();
            e.Property(x => x.SeverityLevel).HasConversion<string>().HasMaxLength(20);
            e.Property(x => x.TriageRiskLevel).HasConversion<string>().HasMaxLength(20);
            e.Property(x => x.RecommendedSpecialtyAr).HasMaxLength(150).IsRequired();
            e.Property(x => x.RecommendedSpecialtyEn).HasMaxLength(150).IsRequired();
            e.HasIndex(x => new { x.UserId, x.CreatedAtUtc });
            e.HasOne(x => x.User)
                .WithMany(u => u.SymptomLogs)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.TriggeredAlert)
                .WithMany(a => a.TriggeredSymptomLogs)
                .HasForeignKey(x => x.TriggeredAlertId)
                .OnDelete(DeleteBehavior.NoAction);
        });

        modelBuilder.Entity<Facility>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.NameAr).HasMaxLength(200).IsRequired();
            e.Property(x => x.NameEn).HasMaxLength(200).IsRequired();
            e.Property(x => x.DistrictAr).HasMaxLength(120).IsRequired();
            e.Property(x => x.DistrictEn).HasMaxLength(120).IsRequired();
            e.Property(x => x.Type).HasConversion<string>().HasMaxLength(30);
            e.Property(x => x.Rating).HasPrecision(3, 2);
            e.Property(x => x.Phone).HasMaxLength(40).IsRequired();
            e.Property(x => x.ServicesJson).HasMaxLength(2000).IsRequired();
        });

        modelBuilder.Entity<Medication>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Name).HasMaxLength(150).IsRequired();
            e.Property(x => x.DosageNote).HasMaxLength(250).IsRequired();
            e.HasIndex(x => new { x.UserId, x.IsActive });
            e.HasOne(x => x.User)
                .WithMany(u => u.Medications)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<MedicationDoseLog>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Status).HasConversion<string>().HasMaxLength(20);
            e.HasIndex(x => new { x.UserId, x.ScheduledForUtc });
            e.HasOne(x => x.Medication)
                .WithMany(m => m.DoseLogs)
                .HasForeignKey(x => x.MedicationId)
                .OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.User)
                .WithMany(u => u.MedicationDoseLogs)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.NoAction);
        });

        modelBuilder.Entity<Appointment>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.PlaceName).HasMaxLength(200).IsRequired();
            e.Property(x => x.DoctorName).HasMaxLength(150);
            e.Property(x => x.Specialty).HasMaxLength(120);
            e.Property(x => x.Status).HasConversion<string>().HasMaxLength(20);
            e.Property(x => x.Notes).HasMaxLength(500);
            e.HasIndex(x => new { x.UserId, x.ScheduledAtUtc });
            e.HasOne(x => x.User)
                .WithMany(u => u.Appointments)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.Facility)
                .WithMany(f => f.Appointments)
                .HasForeignKey(x => x.FacilityId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<LabReport>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.LabName).HasMaxLength(150).IsRequired();
            e.Property(x => x.Title).HasMaxLength(200).IsRequired();
            e.Property(x => x.OriginalFileName).HasMaxLength(260).IsRequired();
            e.Property(x => x.ContentType).HasMaxLength(100).IsRequired();
            e.Property(x => x.StorageKey).HasMaxLength(300).IsRequired();
            e.Property(x => x.Status).HasConversion<string>().HasMaxLength(30);
            e.HasIndex(x => new { x.UserId, x.UploadedAtUtc });
            e.HasOne(x => x.User)
                .WithMany(u => u.LabReports)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<LabMetric>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.TestCode).HasMaxLength(40).IsRequired();
            e.Property(x => x.NameAr).HasMaxLength(120).IsRequired();
            e.Property(x => x.ValueText).HasMaxLength(50).IsRequired();
            e.Property(x => x.Unit).HasMaxLength(30).IsRequired();
            e.Property(x => x.ReferenceRange).HasMaxLength(60).IsRequired();
            e.HasOne(x => x.LabReport)
                .WithMany(r => r.Metrics)
                .HasForeignKey(x => x.LabReportId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<DailyRoutine>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.SleepHours).HasPrecision(4, 2);
            e.HasIndex(x => new { x.UserId, x.Date }).IsUnique();
            e.HasOne(x => x.User)
                .WithMany(u => u.DailyRoutines)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<MealLog>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.MealType).HasConversion<string>().HasMaxLength(20);
            e.Property(x => x.TitleAr).HasMaxLength(150).IsRequired();
            e.Property(x => x.IngredientsAr).HasMaxLength(400).IsRequired();
            e.HasIndex(x => new { x.UserId, x.Date });
            e.HasOne(x => x.User)
                .WithMany(u => u.MealLogs)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<RehabExercise>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Code).HasMaxLength(60).IsRequired();
            e.HasIndex(x => x.Code).IsUnique();
            e.Property(x => x.Category).HasConversion<string>().HasMaxLength(30);
            e.Property(x => x.TitleAr).HasMaxLength(150).IsRequired();
            e.Property(x => x.TitleEn).HasMaxLength(150).IsRequired();
            e.Property(x => x.RepsOrSetsLabelAr).HasMaxLength(80).IsRequired();
            e.Property(x => x.RepsOrSetsLabelEn).HasMaxLength(80).IsRequired();
        });

        modelBuilder.Entity<UserExerciseLog>(e =>
        {
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.UserId, x.ExerciseId, x.Date }).IsUnique();
            e.HasOne(x => x.User)
                .WithMany(u => u.ExerciseLogs)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.Exercise)
                .WithMany(ex => ex.UserLogs)
                .HasForeignKey(x => x.ExerciseId)
                .OnDelete(DeleteBehavior.Restrict);
        });
    }
}
