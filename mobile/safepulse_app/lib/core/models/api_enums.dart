enum SeverityLevel {
  mild('Mild'),
  moderate('Moderate'),
  severe('Severe');

  const SeverityLevel(this.apiValue);
  final String apiValue;

  static SeverityLevel fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => mild,
  );
}

enum TriageRiskLevel {
  low('Low'),
  moderate('Moderate'),
  high('High');

  const TriageRiskLevel(this.apiValue);
  final String apiValue;

  static TriageRiskLevel fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => low,
  );
}

enum RiskAlertStatus {
  active('Active'),
  acknowledged('Acknowledged'),
  dismissed('Dismissed');

  const RiskAlertStatus(this.apiValue);
  final String apiValue;

  static RiskAlertStatus fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => active,
  );
}

enum FacilityType {
  hospital('Hospital'),
  clinic('Clinic'),
  medicalCenter('MedicalCenter'),
  lab('Lab');

  const FacilityType(this.apiValue);
  final String apiValue;

  static FacilityType fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => hospital,
  );
}

enum DoseStatus {
  pending('Pending'),
  taken('Taken'),
  snoozed('Snoozed'),
  skipped('Skipped');

  const DoseStatus(this.apiValue);
  final String apiValue;

  static DoseStatus fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => pending,
  );
}

enum AppointmentStatus {
  upcoming('Upcoming'),
  completed('Completed'),
  cancelled('Cancelled');

  const AppointmentStatus(this.apiValue);
  final String apiValue;

  static AppointmentStatus fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => upcoming,
  );
}

enum LabReportStatus {
  pendingReview('PendingReview'),
  normal('Normal'),
  needsAttention('NeedsAttention'),
  demoParsed('DemoParsed');

  const LabReportStatus(this.apiValue);
  final String apiValue;

  static LabReportStatus fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => pendingReview,
  );
}

enum MealType {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner');

  const MealType(this.apiValue);
  final String apiValue;

  static MealType fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => breakfast,
  );
}

enum RehabCategory {
  walking('Walking'),
  flexibility('Flexibility'),
  strength('Strength'),
  breathing('Breathing');

  const RehabCategory(this.apiValue);
  final String apiValue;

  static RehabCategory fromApiValue(String value) => values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => walking,
  );
}
