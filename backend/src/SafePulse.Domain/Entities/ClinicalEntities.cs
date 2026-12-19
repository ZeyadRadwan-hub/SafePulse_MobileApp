using SafePulse.Domain.Enums;

namespace SafePulse.Domain.Entities;

public class SymptomLog
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public string Description { get; set; } = string.Empty;
    public string? AudioStorageKey { get; set; }
    public string SelectedTagsJson { get; set; } = "[]";
    public string DurationCode { get; set; } = "today";
    public SeverityLevel SeverityLevel { get; set; } = SeverityLevel.Mild;
    public TriageRiskLevel TriageRiskLevel { get; set; } = TriageRiskLevel.Low;
    public string RecommendedSpecialtyAr { get; set; } = string.Empty;
    public string RecommendedSpecialtyEn { get; set; } = string.Empty;
    public Guid? TriggeredAlertId { get; set; }
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;

    public User User { get; set; } = null!;
    public RiskAlert? TriggeredAlert { get; set; }
}

public class RiskAlert
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public string Source { get; set; } = "Triage";
    public int HeartRateBpm { get; set; }
    public string ActivitySummary { get; set; } = string.Empty;
    public int DurationMinutes { get; set; }
    public string ReasonsJson { get; set; } = "[]";
    public RiskAlertStatus Status { get; set; } = RiskAlertStatus.Active;
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
    public DateTime? ResolvedAtUtc { get; set; }

    public User User { get; set; } = null!;
    public ICollection<SymptomLog> TriggeredSymptomLogs { get; set; } = [];
}

public class Facility
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string NameAr { get; set; } = string.Empty;
    public string NameEn { get; set; } = string.Empty;
    public string DistrictAr { get; set; } = string.Empty;
    public string DistrictEn { get; set; } = string.Empty;
    public FacilityType Type { get; set; } = FacilityType.Hospital;
    public double Latitude { get; set; }
    public double Longitude { get; set; }
    public bool IsOpenNow { get; set; } = true;
    public bool IsEmergency24h { get; set; }
    public decimal Rating { get; set; }
    public int AvailableBeds { get; set; }
    public int WaitTimeMinutes { get; set; }
    public string Phone { get; set; } = string.Empty;
    public string ServicesJson { get; set; } = "[]";

    public ICollection<Appointment> Appointments { get; set; } = [];
}
