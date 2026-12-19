import 'api_enums.dart';

class AuthUserSummary {
  const AuthUserSummary({
    required this.id,
    required this.fullName,
    required this.email,
    required this.preferredLanguage,
    required this.onboardingCompleted,
    required this.motivationalStars,
  });

  final String id;
  final String fullName;
  final String email;
  final String preferredLanguage;
  final bool onboardingCompleted;
  final int motivationalStars;

  factory AuthUserSummary.fromJson(Map<String, dynamic> json) =>
      AuthUserSummary(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        preferredLanguage: (json['preferredLanguage'] as String?) ?? 'ar',
        onboardingCompleted: (json['onboardingCompleted'] as bool?) ?? false,
        motivationalStars: (json['motivationalStars'] as num?)?.toInt() ?? 0,
      );
}

class AuthResponseDto {
  const AuthResponseDto({
    required this.accessToken,
    required this.expiresAtUtc,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final DateTime expiresAtUtc;
  final String refreshToken;
  final AuthUserSummary user;

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) =>
      AuthResponseDto(
        accessToken: json['accessToken'] as String,
        expiresAtUtc: DateTime.parse(json['expiresAtUtc'] as String),
        refreshToken: json['refreshToken'] as String,
        user: AuthUserSummary.fromJson(json['user'] as Map<String, dynamic>),
      );
}

class ChronicConditionDto {
  const ChronicConditionDto({
    required this.code,
    required this.nameAr,
    required this.nameEn,
  });

  final String code;
  final String nameAr;
  final String nameEn;

  factory ChronicConditionDto.fromJson(Map<String, dynamic> json) =>
      ChronicConditionDto(
        code: json['code'] as String,
        nameAr: json['nameAr'] as String,
        nameEn: json['nameEn'] as String,
      );

  String localizedName(String languageCode) =>
      languageCode == 'en' ? nameEn : nameAr;
}

class ProfileDto {
  const ProfileDto({
    required this.id,
    required this.fullName,
    required this.email,
    this.age,
    this.dateOfBirth,
    this.bloodType,
    this.lastDonationDate,
    required this.preferredLanguage,
    required this.carePlanTier,
    required this.motivationalStars,
    required this.onboardingCompleted,
    required this.chronicConditions,
  });

  final String id;
  final String fullName;
  final String email;
  final int? age;
  final String? dateOfBirth;
  final String? bloodType;
  final String? lastDonationDate;
  final String preferredLanguage;
  final String carePlanTier;
  final int motivationalStars;
  final bool onboardingCompleted;
  final List<ChronicConditionDto> chronicConditions;

  factory ProfileDto.fromJson(Map<String, dynamic> json) => ProfileDto(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    age: (json['age'] as num?)?.toInt(),
    dateOfBirth: json['dateOfBirth'] as String?,
    bloodType: json['bloodType'] as String?,
    lastDonationDate: json['lastDonationDate'] as String?,
    preferredLanguage: (json['preferredLanguage'] as String?) ?? 'ar',
    carePlanTier: (json['carePlanTier'] as String?) ?? 'خطة الرعاية الأساسية',
    motivationalStars: (json['motivationalStars'] as num?)?.toInt() ?? 0,
    onboardingCompleted: (json['onboardingCompleted'] as bool?) ?? false,
    chronicConditions: (json['chronicConditions'] as List<dynamic>? ?? const [])
        .map((e) => ChronicConditionDto.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class LabMetricDto {
  const LabMetricDto({
    required this.id,
    required this.testCode,
    required this.nameAr,
    required this.valueText,
    required this.unit,
    required this.referenceRange,
    required this.isAbnormal,
  });

  final String id;
  final String testCode;
  final String nameAr;
  final String valueText;
  final String unit;
  final String referenceRange;
  final bool isAbnormal;

  factory LabMetricDto.fromJson(Map<String, dynamic> json) => LabMetricDto(
    id: json['id'] as String,
    testCode: json['testCode'] as String,
    nameAr: json['nameAr'] as String,
    valueText: json['valueText'] as String,
    unit: json['unit'] as String,
    referenceRange: json['referenceRange'] as String,
    isAbnormal: (json['isAbnormal'] as bool?) ?? false,
  );
}

class LabReportDetailDto {
  const LabReportDetailDto({
    required this.id,
    required this.labName,
    required this.title,
    required this.originalFileName,
    required this.contentType,
    required this.fileSizeBytes,
    required this.status,
    required this.isDemoParsed,
    required this.uploadedAtUtc,
    required this.metrics,
  });

  final String id;
  final String labName;
  final String title;
  final String originalFileName;
  final String contentType;
  final int fileSizeBytes;
  final LabReportStatus status;
  final bool isDemoParsed;
  final DateTime uploadedAtUtc;
  final List<LabMetricDto> metrics;

  factory LabReportDetailDto.fromJson(Map<String, dynamic> json) =>
      LabReportDetailDto(
        id: json['id'] as String,
        labName: (json['labName'] as String?) ?? 'مختبر',
        title: (json['title'] as String?) ?? 'تحليل مخبري',
        originalFileName: (json['originalFileName'] as String?) ?? '',
        contentType:
            (json['contentType'] as String?) ?? 'application/octet-stream',
        fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
        status: LabReportStatus.fromApiValue(
          (json['status'] as String?) ?? 'PendingReview',
        ),
        isDemoParsed: (json['isDemoParsed'] as bool?) ?? false,
        uploadedAtUtc: DateTime.parse(json['uploadedAtUtc'] as String),
        metrics: (json['metrics'] as List<dynamic>? ?? const [])
            .map((e) => LabMetricDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class SymptomLogDto {
  const SymptomLogDto({
    required this.id,
    required this.description,
    required this.selectedTags,
    required this.durationCode,
    required this.severityLevel,
    required this.triageRiskLevel,
    required this.recommendedSpecialtyAr,
    required this.recommendedSpecialtyEn,
    required this.guidanceMessageAr,
    required this.guidanceMessageEn,
    this.triggeredAlertId,
    required this.hasAudio,
    required this.createdAtUtc,
  });

  final String id;
  final String description;
  final List<String> selectedTags;
  final String durationCode;
  final SeverityLevel severityLevel;
  final TriageRiskLevel triageRiskLevel;
  final String recommendedSpecialtyAr;
  final String recommendedSpecialtyEn;
  final String guidanceMessageAr;
  final String guidanceMessageEn;
  final String? triggeredAlertId;
  final bool hasAudio;
  final DateTime createdAtUtc;

  factory SymptomLogDto.fromJson(Map<String, dynamic> json) => SymptomLogDto(
    id: json['id'] as String,
    description: json['description'] as String,
    selectedTags: (json['selectedTags'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    durationCode: json['durationCode'] as String,
    severityLevel: SeverityLevel.fromApiValue(json['severityLevel'] as String),
    triageRiskLevel: TriageRiskLevel.fromApiValue(
      json['triageRiskLevel'] as String,
    ),
    recommendedSpecialtyAr: json['recommendedSpecialtyAr'] as String,
    recommendedSpecialtyEn: json['recommendedSpecialtyEn'] as String,
    guidanceMessageAr: json['guidanceMessageAr'] as String,
    guidanceMessageEn: json['guidanceMessageEn'] as String,
    triggeredAlertId: json['triggeredAlertId'] as String?,
    hasAudio: (json['hasAudio'] as bool?) ?? false,
    createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
  );
}
