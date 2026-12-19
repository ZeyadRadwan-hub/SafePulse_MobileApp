using SafePulse.Domain.Enums;

namespace SafePulse.Application.Symptoms;

public static class MedicalDisclaimers
{
    public const string SymptomCheckerAr =
        "هذه الأداة للاسترشاد فقط ولا تغني عن استشارة الطبيب. إذا كانت حالتك طارئة اتصل بالإسعاف فوراً.";

    public const string SymptomCheckerEn =
        "This tool is for guidance only and does not replace a physician consultation. If your condition is an emergency, call emergency services immediately.";

    public const string EarlyWarningAlertAr =
        "التطبيق ده مش دكتور • ده بس تنبيه وهنت • تنبيه مبكر من بياناتك مش تشخيص طبي.";

    public const string EarlyWarningAlertEn =
        "This app is not a doctor • This is only an early warning hint based on your data, not a medical diagnosis.";
}

public sealed record TriageAssessment(
    TriageRiskLevel RiskLevel,
    string RecommendedSpecialtyAr,
    string RecommendedSpecialtyEn,
    string GuidanceMessageAr,
    string GuidanceMessageEn,
    bool ShouldTriggerAlert,
    int EstimatedHeartRateBpm,
    string AlertActivitySummary,
    IReadOnlyList<AlertReasonDto> AlertReasons);

public interface ITriageService
{
    TriageAssessment Evaluate(string description, IReadOnlyList<string> selectedTags, string durationCode, SeverityLevel severityLevel);
}

public sealed class DeterministicTriageService : ITriageService
{
    private static readonly string[] RedFlagKeywords =
    [
        "ألم صدر", "الم صدر", "صدر", "ضيق تنفس", "صعوبة تنفس", "إغماء", "اغماء",
        "chest pain", "chest_pain", "shortness of breath", "shortness_of_breath", "fainting"
    ];

    private static readonly string[] NeuroKeywords =
    [
        "صداع", "دوخة", "دوار", "headache", "dizziness"
    ];

    private static readonly string[] RespiratoryKeywords =
    [
        "سعال", "كحة", "التهاب حلق", "حرارة", "حمى", "cough", "fever", "sore throat"
    ];

    private static readonly string[] GastroKeywords =
    [
        "بطن", "معدة", "غثيان", "مغص", "abdominal", "nausea", "stomach"
    ];

    public TriageAssessment Evaluate(
        string description,
        IReadOnlyList<string> selectedTags,
        string durationCode,
        SeverityLevel severityLevel)
    {
        var combined = $"{description} {string.Join(' ', selectedTags)}".ToLowerInvariant();
        var hasRedFlag = RedFlagKeywords.Any(k => combined.Contains(k, StringComparison.OrdinalIgnoreCase));

        if (hasRedFlag || severityLevel == SeverityLevel.Severe)
        {
            var isRespiratory = combined.Contains("تنفس") || combined.Contains("breath");
            var specialtyAr = isRespiratory ? "طوارئ / أمراض الصدر والقلب" : "طوارئ / طب القلب والباطنة";
            var specialtyEn = isRespiratory ? "Emergency / Pulmonology & Cardiology" : "Emergency / Cardiology & Internal Medicine";

            var reasons = new List<AlertReasonDto>
            {
                new("مؤشر خطورة مرتفع في الأعراض", "تم رصد أعراض تتطلب تقييماً طبياً عاجلاً.", "High-risk symptom indicator", "Symptoms detected require urgent medical evaluation."),
                new("شدة الأعراض", severityLevel == SeverityLevel.Severe ? "تم تسجيل شدة الألم بمستوى شديد." : "ظهرت علامات تحذيرية تستدعي الانتباه الفوري.", "Symptom severity", severityLevel == SeverityLevel.Severe ? "Severity was logged as Severe." : "Warning indicators require immediate attention.")
            };

            return new TriageAssessment(
                TriageRiskLevel.High,
                specialtyAr,
                specialtyEn,
                "الأعراض المسجلة تستدعي تقييماً طبياً عاجلاً. يُرجى التوجه لأقرب طوارئ أو التواصل مع الطبيب فوراً.",
                "Logged symptoms warrant urgent medical evaluation. Please visit the nearest emergency facility or contact a doctor immediately.",
                ShouldTriggerAlert: true,
                EstimatedHeartRateBpm: 128,
                AlertActivitySummary: "أعراض عالية الخطورة",
                AlertReasons: reasons);
        }

        var (recAr, recEn) = ResolveSpecialty(combined);

        if (severityLevel == SeverityLevel.Moderate || durationCode is "2_3_days" or "week_plus")
        {
            return new TriageAssessment(
                TriageRiskLevel.Moderate,
                recAr,
                recEn,
                "يُنصح بحجز استشارة طبية للمتابعة خلال أقرب وقت ومراقبة أي تغير في الأعراض.",
                "Consider scheduling a medical consultation soon and monitor any change in your symptoms.",
                ShouldTriggerAlert: false,
                EstimatedHeartRateBpm: 0,
                AlertActivitySummary: string.Empty,
                AlertReasons: []);
        }

        return new TriageAssessment(
            TriageRiskLevel.Low,
            recAr,
            recEn,
            "أعراض خفيفة؛ استمر في الراحة وشرب الماء وتابع حالتك، واستشر الطبيب إذا استمرت أو ساءت.",
            "Mild symptoms; rest, stay hydrated, monitor your condition, and consult a doctor if symptoms persist or worsen.",
            ShouldTriggerAlert: false,
            EstimatedHeartRateBpm: 0,
            AlertActivitySummary: string.Empty,
            AlertReasons: []);
    }

    private static (string Ar, string En) ResolveSpecialty(string text)
    {
        if (NeuroKeywords.Any(k => text.Contains(k, StringComparison.OrdinalIgnoreCase)))
        {
            return ("طب باطني / أعصاب", "Internal Medicine / Neurology");
        }
        if (RespiratoryKeywords.Any(k => text.Contains(k, StringComparison.OrdinalIgnoreCase)))
        {
            return ("طب عام / أنف وأذن وحنجرة", "General Practice / ENT");
        }
        if (GastroKeywords.Any(k => text.Contains(k, StringComparison.OrdinalIgnoreCase)))
        {
            return ("طب باطني / جهاز هضمي", "Internal Medicine / Gastroenterology");
        }
        return ("طب الأسرة / طب عام", "Family Medicine / General Practice");
    }
}
