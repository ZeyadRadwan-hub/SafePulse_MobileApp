import 'api_enums.dart';

class RiskAlertDto {
  RiskAlertDto({
    required this.id,
    required this.heartRateBpm,
    required this.activitySummary,
    required this.durationMinutes,
    required this.reasons,
    required this.status,
    required this.disclaimerAr,
  });
  final String id;
  final int heartRateBpm;
  final String activitySummary;
  final int durationMinutes;
  final List<Map<String, String>> reasons;
  final RiskAlertStatus status;
  final String disclaimerAr;

  factory RiskAlertDto.fromJson(Map<String, dynamic> json) => RiskAlertDto(
    id: json['id'] as String,
    heartRateBpm: (json['heartRateBpm'] as num).toInt(),
    activitySummary: (json['activitySummary'] as String?) ?? '',
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    reasons: (json['reasons'] as List<dynamic>? ?? const [])
        .map(
          (e) => {
            'titleAr': (e['titleAr'] as String?) ?? '',
            'detailAr': (e['detailAr'] as String?) ?? '',
          },
        )
        .toList(),
    status: RiskAlertStatus.fromApiValue(
      (json['status'] as String?) ?? 'Active',
    ),
    disclaimerAr: (json['disclaimerAr'] as String?) ?? '',
  );
}

class DoseDto {
  DoseDto({
    required this.id,
    required this.medicationName,
    required this.dosageNote,
    required this.scheduledTime,
    required this.status,
  });
  final String id;
  final String medicationName;
  final String dosageNote;
  final String scheduledTime;
  final DoseStatus status;
  factory DoseDto.fromJson(Map<String, dynamic> json) => DoseDto(
    id: json['id'] as String,
    medicationName: (json['medicationName'] as String?) ?? '',
    dosageNote: (json['dosageNote'] as String?) ?? '',
    scheduledTime: (json['scheduledTime'] as String?) ?? '',
    status: DoseStatus.fromApiValue((json['status'] as String?) ?? 'Pending'),
  );
}

class TodayDosesDto {
  TodayDosesDto({
    required this.adherencePercent,
    required this.takenCount,
    required this.totalCount,
    required this.doses,
  });
  final int adherencePercent, takenCount, totalCount;
  final List<DoseDto> doses;
  factory TodayDosesDto.fromJson(Map<String, dynamic> json) => TodayDosesDto(
    adherencePercent: (json['adherencePercent'] as num?)?.toInt() ?? 0,
    takenCount: (json['takenCount'] as num?)?.toInt() ?? 0,
    totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    doses: (json['doses'] as List<dynamic>? ?? const [])
        .map((e) => DoseDto.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class MedicationDto {
  MedicationDto({
    required this.id,
    required this.name,
    required this.dosageNote,
    required this.scheduledTime,
    required this.durationDays,
    required this.timesPerDay,
  });
  final String id, name, dosageNote, scheduledTime;
  final int durationDays, timesPerDay;
  factory MedicationDto.fromJson(Map<String, dynamic> json) => MedicationDto(
    id: json['id'] as String,
    name: (json['name'] as String?) ?? '',
    dosageNote: (json['dosageNote'] as String?) ?? '',
    scheduledTime: (json['scheduledTime'] as String?) ?? '',
    durationDays: (json['durationDays'] as num?)?.toInt() ?? 1,
    timesPerDay: (json['timesPerDay'] as num?)?.toInt() ?? 1,
  );
}

class AppointmentDto {
  AppointmentDto({
    required this.id,
    required this.placeName,
    required this.doctorName,
    required this.specialty,
    required this.scheduledAtUtc,
    required this.reminderMinutesBefore,
  });
  final String id, placeName;
  final String? doctorName, specialty;
  final DateTime scheduledAtUtc;
  final int reminderMinutesBefore;
  factory AppointmentDto.fromJson(Map<String, dynamic> json) => AppointmentDto(
    id: json['id'] as String,
    placeName: (json['placeName'] as String?) ?? '',
    doctorName: json['doctorName'] as String?,
    specialty: json['specialty'] as String?,
    scheduledAtUtc: DateTime.parse(json['scheduledAtUtc'] as String),
    reminderMinutesBefore:
        (json['reminderMinutesBefore'] as num?)?.toInt() ?? 30,
  );
}

class FacilityDto {
  FacilityDto({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.type,
    required this.distanceKm,
    required this.rating,
    required this.availableBeds,
    required this.waitTimeMinutes,
    required this.phone,
    required this.isOpenNow,
    required this.isEmergency24h,
  });
  final String id, nameAr, nameEn, phone;
  final FacilityType type;
  final double distanceKm, rating;
  final int availableBeds, waitTimeMinutes;
  final bool isOpenNow, isEmergency24h;
  factory FacilityDto.fromJson(Map<String, dynamic> json) => FacilityDto(
    id: json['id'] as String,
    nameAr: (json['nameAr'] as String?) ?? '',
    nameEn: (json['nameEn'] as String?) ?? '',
    type: FacilityType.fromApiValue((json['type'] as String?) ?? 'Hospital'),
    distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    availableBeds: (json['availableBeds'] as num?)?.toInt() ?? 0,
    waitTimeMinutes: (json['waitTimeMinutes'] as num?)?.toInt() ?? 0,
    phone: (json['phone'] as String?) ?? '',
    isOpenNow: (json['isOpenNow'] as bool?) ?? false,
    isEmergency24h: (json['isEmergency24h'] as bool?) ?? false,
  );
}

class RoutineDto {
  RoutineDto({
    required this.waterCups,
    required this.waterTarget,
    required this.stepsCount,
    required this.stepsTarget,
    required this.activeMinutes,
    required this.activeTarget,
    required this.reminderEnabled,
  });
  final int waterCups,
      waterTarget,
      stepsCount,
      stepsTarget,
      activeMinutes,
      activeTarget;
  final bool reminderEnabled;
  factory RoutineDto.fromJson(Map<String, dynamic> json) => RoutineDto(
    waterCups: (json['waterCups'] as num?)?.toInt() ?? 0,
    waterTarget: (json['waterTarget'] as num?)?.toInt() ?? 8,
    stepsCount: (json['stepsCount'] as num?)?.toInt() ?? 0,
    stepsTarget: (json['stepsTarget'] as num?)?.toInt() ?? 10000,
    activeMinutes: (json['activeMinutes'] as num?)?.toInt() ?? 0,
    activeTarget: (json['activeTarget'] as num?)?.toInt() ?? 30,
    reminderEnabled: (json['reminderEnabled'] as bool?) ?? false,
  );
}

class MealDto {
  MealDto({
    required this.id,
    required this.titleAr,
    required this.calories,
    required this.proteinGrams,
    required this.fiberGrams,
    required this.isCompleted,
    required this.mealType,
  });
  final String id, titleAr;
  final int calories;
  final double proteinGrams, fiberGrams;
  final bool isCompleted;
  final MealType mealType;
  factory MealDto.fromJson(Map<String, dynamic> json) => MealDto(
    id: json['id'] as String,
    titleAr: (json['titleAr'] as String?) ?? '',
    calories: (json['calories'] as num?)?.toInt() ?? 0,
    proteinGrams: (json['proteinGrams'] as num?)?.toDouble() ?? 0,
    fiberGrams: (json['fiberGrams'] as num?)?.toDouble() ?? 0,
    isCompleted: (json['isCompleted'] as bool?) ?? false,
    mealType: MealType.fromApiValue(
      (json['mealType'] as String?) ?? 'Breakfast',
    ),
  );
}

class RehabExerciseDto {
  RehabExerciseDto({
    required this.id,
    required this.category,
    required this.titleAr,
    required this.titleEn,
    required this.durationMinutes,
    required this.isCompleted,
  });
  final String id, titleAr, titleEn;
  final RehabCategory category;
  final int durationMinutes;
  final bool isCompleted;
  factory RehabExerciseDto.fromJson(Map<String, dynamic> json) =>
      RehabExerciseDto(
        id: json['id'] as String,
        category: RehabCategory.fromApiValue(
          (json['category'] as String?) ?? 'Walking',
        ),
        titleAr: (json['titleAr'] as String?) ?? '',
        titleEn: (json['titleEn'] as String?) ?? '',
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 5,
        isCompleted: (json['isCompleted'] as bool?) ?? false,
      );
}

class RehabDto {
  RehabDto({
    required this.completedCount,
    required this.totalCount,
    required this.completionPercent,
    required this.exercises,
  });
  final int completedCount, totalCount, completionPercent;
  final List<RehabExerciseDto> exercises;
  factory RehabDto.fromJson(Map<String, dynamic> json) => RehabDto(
    completedCount: (json['completedCount'] as num?)?.toInt() ?? 0,
    totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    completionPercent: (json['completionPercent'] as num?)?.toInt() ?? 0,
    exercises: (json['exercises'] as List<dynamic>? ?? const [])
        .map((e) => RehabExerciseDto.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
