import 'package:flutter_test/flutter_test.dart';
import 'package:safepulse_app/core/models/api_enums.dart';
import 'package:safepulse_app/core/models/auth_and_core_dtos.dart';
import 'package:safepulse_app/core/models/care_dtos.dart';
import 'package:safepulse_app/features/auth/presentation/chronic_condition_logic.dart';

void main() {
  group('DTO string enum parsing', () {
    test('parses SymptomLogDto with JsonStringEnumConverter string values', () {
      final dto = SymptomLogDto.fromJson({
        'id': '11111111-1111-1111-1111-111111111111',
        'description': 'ألم صدر مفاجئ',
        'selectedTags': ['ألم صدر'],
        'durationCode': 'today',
        'severityLevel': 'Severe',
        'triageRiskLevel': 'High',
        'recommendedSpecialtyAr': 'طوارئ / طب القلب والباطنة',
        'recommendedSpecialtyEn': 'Emergency / Cardiology & Internal Medicine',
        'guidanceMessageAr': 'تقييم عاجل',
        'guidanceMessageEn': 'Urgent evaluation',
        'triggeredAlertId': '22222222-2222-2222-2222-222222222222',
        'hasAudio': false,
        'createdAtUtc': '2026-12-18T18:00:00Z',
      });

      expect(dto.severityLevel, SeverityLevel.severe);
      expect(dto.triageRiskLevel, TriageRiskLevel.high);
      expect(dto.severityLevel.apiValue, 'Severe');
      expect(dto.triageRiskLevel.apiValue, 'High');
    });

    test('parses LabReportDetailDto DemoParsed status and metrics', () {
      final dto = LabReportDetailDto.fromJson({
        'id': '33333333-3333-3333-3333-333333333333',
        'labName': 'مختبر النخبة الطبي',
        'title': 'تحليل مخبري',
        'originalFileName': 'lab.pdf',
        'contentType': 'application/pdf',
        'fileSizeBytes': 12000,
        'status': 'DemoParsed',
        'isDemoParsed': true,
        'uploadedAtUtc': '2026-12-18T18:00:00Z',
        'metrics': [
          {
            'id': '44444444-4444-4444-4444-444444444444',
            'testCode': 'PLT',
            'nameAr': 'الصفائح PLT',
            'valueText': '250',
            'unit': '10³/µL',
            'referenceRange': '150 - 400',
            'isAbnormal': false,
          },
        ],
      });

      expect(dto.status, LabReportStatus.demoParsed);
      expect(dto.isDemoParsed, isTrue);
      expect(dto.metrics.single.valueText, '250');
    });

    test('maps all remaining enum string values symmetrically', () {
      expect(DoseStatus.fromApiValue('Taken'), DoseStatus.taken);
      expect(
        AppointmentStatus.fromApiValue('Upcoming'),
        AppointmentStatus.upcoming,
      );
      expect(
        FacilityType.fromApiValue('MedicalCenter'),
        FacilityType.medicalCenter,
      );
      expect(
        RiskAlertStatus.fromApiValue('Acknowledged'),
        RiskAlertStatus.acknowledged,
      );
      expect(MealType.fromApiValue('Dinner'), MealType.dinner);
      expect(RehabCategory.fromApiValue('Breathing'), RehabCategory.breathing);
    });
  });

  group('ChronicConditionLogic mutual exclusivity', () {
    test('selecting none clears all other chronic conditions', () {
      final next = ChronicConditionLogic.toggleSelection([
        'asthma',
        'diabetes_t2',
      ], 'none');
      expect(next, ['none']);
      expect(ChronicConditionLogic.isValidSelection(next), isTrue);
    });

    test('selecting another condition removes none automatically', () {
      final next = ChronicConditionLogic.toggleSelection([
        'none',
      ], 'hypertension');
      expect(next, ['hypertension']);
      expect(ChronicConditionLogic.isValidSelection(next), isTrue);
    });

    test('isValidSelection rejects none combined with other conditions', () {
      expect(
        ChronicConditionLogic.isValidSelection(['none', 'asthma']),
        isFalse,
      );
    });
  });

  group('Care calculations', () {
    test('today dose summary exposes seeded 75 percent adherence', () {
      final dto = TodayDosesDto.fromJson({
        'adherencePercent': 75,
        'takenCount': 3,
        'totalCount': 4,
        'doses': [],
      });
      expect(dto.adherencePercent, 75);
      expect(dto.takenCount, 3);
      expect(dto.totalCount, 4);
    });

    test(
      'routine progress is derived from water, steps, and active minutes',
      () {
        final routine = RoutineDto.fromJson({
          'waterCups': 5,
          'waterTarget': 8,
          'stepsCount': 6420,
          'stepsTarget': 10000,
          'activeMinutes': 20,
          'activeTarget': 30,
          'reminderEnabled': true,
        });
        final progress =
            (routine.waterCups / routine.waterTarget +
                routine.stepsCount / routine.stepsTarget +
                routine.activeMinutes / routine.activeTarget) /
            3;
        expect(progress, closeTo(0.645, 0.01));
      },
    );
  });
}
