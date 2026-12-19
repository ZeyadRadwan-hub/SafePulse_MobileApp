namespace SafePulse.Domain.Enums;

public enum SeverityLevel
{
    Mild = 1,
    Moderate = 2,
    Severe = 3
}

public enum TriageRiskLevel
{
    Low = 1,
    Moderate = 2,
    High = 3
}

public enum RiskAlertStatus
{
    Active = 1,
    Acknowledged = 2,
    Dismissed = 3
}

public enum FacilityType
{
    Hospital = 1,
    Clinic = 2,
    MedicalCenter = 3,
    Lab = 4
}

public enum DoseStatus
{
    Pending = 1,
    Taken = 2,
    Snoozed = 3,
    Skipped = 4
}

public enum AppointmentStatus
{
    Upcoming = 1,
    Completed = 2,
    Cancelled = 3
}

public enum LabReportStatus
{
    PendingReview = 1,
    Normal = 2,
    NeedsAttention = 3,
    DemoParsed = 4
}

public enum MealType
{
    Breakfast = 1,
    Lunch = 2,
    Dinner = 3
}

public enum RehabCategory
{
    Walking = 1,
    Flexibility = 2,
    Strength = 3,
    Breathing = 4
}
