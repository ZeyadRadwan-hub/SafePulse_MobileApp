using SafePulse.Domain.Enums;

namespace SafePulse.Domain.Entities;

public class Medication
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string DosageNote { get; set; } = string.Empty;
    public TimeOnly ScheduledTime { get; set; }
    public int DurationDays { get; set; } = 7;
    public int TimesPerDay { get; set; } = 1;
    public bool IsActive { get; set; } = true;
    public DateOnly StartDate { get; set; }
    public DateOnly EndDate { get; set; }
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;

    public User User { get; set; } = null!;
    public ICollection<MedicationDoseLog> DoseLogs { get; set; } = [];
}

public class MedicationDoseLog
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid MedicationId { get; set; }
    public Guid UserId { get; set; }
    public DateTime ScheduledForUtc { get; set; }
    public DoseStatus Status { get; set; } = DoseStatus.Pending;
    public DateTime? TakenAtUtc { get; set; }
    public DateTime? SnoozedUntilUtc { get; set; }

    public Medication Medication { get; set; } = null!;
    public User User { get; set; } = null!;
}

public class Appointment
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public Guid? FacilityId { get; set; }
    public string PlaceName { get; set; } = string.Empty;
    public string? DoctorName { get; set; }
    public string? Specialty { get; set; }
    public DateTime ScheduledAtUtc { get; set; }
    public int ReminderMinutesBefore { get; set; } = 30;
    public AppointmentStatus Status { get; set; } = AppointmentStatus.Upcoming;
    public string? Notes { get; set; }
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;

    public User User { get; set; } = null!;
    public Facility? Facility { get; set; }
}

public class LabReport
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public string LabName { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
    public string OriginalFileName { get; set; } = string.Empty;
    public string ContentType { get; set; } = string.Empty;
    public long FileSizeBytes { get; set; }
    public string StorageKey { get; set; } = string.Empty;
    public LabReportStatus Status { get; set; } = LabReportStatus.PendingReview;
    public DateTime UploadedAtUtc { get; set; } = DateTime.UtcNow;

    public User User { get; set; } = null!;
    public ICollection<LabMetric> Metrics { get; set; } = [];
}

public class LabMetric
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid LabReportId { get; set; }
    public string TestCode { get; set; } = string.Empty;
    public string NameAr { get; set; } = string.Empty;
    public string ValueText { get; set; } = string.Empty;
    public string Unit { get; set; } = string.Empty;
    public string ReferenceRange { get; set; } = string.Empty;
    public bool IsAbnormal { get; set; }

    public LabReport LabReport { get; set; } = null!;
}
