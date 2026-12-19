import '../../../core/models/auth_and_core_dtos.dart';
import '../../../core/models/care_dtos.dart';
import '../../../core/network/api_client.dart';

class CareRepository {
  CareRepository(this.api);
  final ApiClient api;

  Future<List<RiskAlertDto>> alerts() async =>
      (await api.get<List<dynamic>>('/alerts')).data
          ?.map((e) => RiskAlertDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [];

  Future<RiskAlertDto> simulateAlert() async => RiskAlertDto.fromJson(
    (await api.post<Map<String, dynamic>>('/alerts/simulate')).data!,
  );

  Future<RiskAlertDto> acknowledgeAlert(String id) async =>
      RiskAlertDto.fromJson(
        (await api.post<Map<String, dynamic>>('/alerts/$id/acknowledge')).data!,
      );

  Future<RiskAlertDto> dismissAlert(String id) async => RiskAlertDto.fromJson(
    (await api.post<Map<String, dynamic>>('/alerts/$id/dismiss')).data!,
  );

  Future<TodayDosesDto> todayDoses() async => TodayDosesDto.fromJson(
    (await api.get<Map<String, dynamic>>('/doses/today')).data!,
  );

  Future<List<Map<String, dynamic>>> weeklySummary() async =>
      (await api.get<List<dynamic>>('/doses/weekly-summary')).data
          ?.cast<Map<String, dynamic>>() ??
      [];

  Future<Map<String, dynamic>> takeDose(String id) async =>
      (await api.post<Map<String, dynamic>>('/doses/$id/take')).data!;

  Future<void> snoozeDose(String id, int minutes) async =>
      api.post<void>('/doses/$id/snooze', data: {'minutes': minutes});

  Future<List<MedicationDto>> medications() async =>
      (await api.get<List<dynamic>>('/medications')).data
          ?.map((e) => MedicationDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [];

  Future<MedicationDto> createMedication(Map<String, dynamic> data) async =>
      MedicationDto.fromJson(
        (await api.post<Map<String, dynamic>>(
          '/medications',
          data: data,
        )).data!,
      );

  Future<void> deleteMedication(String id) async =>
      api.delete<void>('/medications/$id');

  Future<List<AppointmentDto>> appointments() async =>
      (await api.get<List<dynamic>>('/appointments')).data
          ?.map((e) => AppointmentDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [];

  Future<AppointmentDto> createAppointment(Map<String, dynamic> data) async =>
      AppointmentDto.fromJson(
        (await api.post<Map<String, dynamic>>(
          '/appointments',
          data: data,
        )).data!,
      );

  Future<void> deleteAppointment(String id) async =>
      api.delete<void>('/appointments/$id');

  Future<List<FacilityDto>> facilities({
    String? query,
    String filter = 'nearest',
  }) async {
    final response = await api.get<List<dynamic>>(
      '/facilities',
      queryParameters: {
        'lat': 24.7136,
        'lng': 46.6753,
        'query': query ?? '',
        'filter': filter,
        'radiusKm': 25,
      },
    );
    return response.data
            ?.map((e) => FacilityDto.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  Future<RoutineDto> routine() async => RoutineDto.fromJson(
    (await api.get<Map<String, dynamic>>('/routine/today')).data!,
  );

  Future<RoutineDto> patchRoutine(Map<String, dynamic> data) async =>
      RoutineDto.fromJson(
        (await api.patch<Map<String, dynamic>>(
          '/routine/today',
          data: data,
        )).data!,
      );

  Future<List<MealDto>> meals() async =>
      (await api.get<List<dynamic>>('/meals/today')).data
          ?.map((e) => MealDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [];

  Future<MealDto> toggleMeal(String id) async => MealDto.fromJson(
    (await api.post<Map<String, dynamic>>('/meals/$id/toggle')).data!,
  );

  Future<RehabDto> rehab() async => RehabDto.fromJson(
    (await api.get<Map<String, dynamic>>('/rehab/today')).data!,
  );

  Future<Map<String, dynamic>> toggleRehab(String id) async =>
      (await api.post<Map<String, dynamic>>('/rehab/$id/toggle')).data!;

  Future<List<SymptomLogDto>> symptoms() async =>
      (await api.get<List<dynamic>>('/symptoms')).data
          ?.map((e) => SymptomLogDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [];

  Future<SymptomLogDto> createSymptom(Map<String, dynamic> data) async =>
      SymptomLogDto.fromJson(
        (await api.post<Map<String, dynamic>>('/symptoms', data: data)).data!,
      );

  Future<List<LabReportDetailDto>> labs() async =>
      (await api.get<List<dynamic>>('/labs')).data
          ?.map((e) => LabReportDetailDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [];

  Future<ProfileDto> getProfile() async => ProfileDto.fromJson(
    (await api.get<Map<String, dynamic>>('/profile')).data!,
  );

  Future<ProfileDto> updateProfile(Map<String, dynamic> data) async =>
      ProfileDto.fromJson(
        (await api.put<Map<String, dynamic>>('/profile', data: data)).data!,
      );

  Future<ProfileDto> updateConditions(List<String> codes) async =>
      ProfileDto.fromJson(
        (await api.put<Map<String, dynamic>>(
          '/profile/chronic-conditions',
          data: {'conditionCodes': codes},
        )).data!,
      );
}
