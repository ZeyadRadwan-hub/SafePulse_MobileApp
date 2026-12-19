// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/care_dtos.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/safepulse_logo.dart';
import '../../alerts/presentation/risk_alert_overlay.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  RoutineDto? routine;
  TodayDosesDto? doses;
  List<AppointmentDto> appointments = const [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final care = ref.read(careRepositoryProvider);
      final results = await Future.wait([
        care.routine(),
        care.todayDoses(),
        care.appointments(),
      ]);
      if (!mounted) return;
      setState(() {
        routine = results[0] as RoutineDto;
        doses = results[1] as TodayDosesDto;
        appointments = results[2] as List<AppointmentDto>;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'تعذر تحميل بيانات الرعاية';
        loading = false;
      });
    }
  }

  Future<void> _addWater() async {
    if (routine == null) return;
    try {
      final updated = await ref.read(careRepositoryProvider).patchRoutine({
        'waterDelta': 1,
      });
      setState(() => routine = updated);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحديث عدد أكواب الماء')),
      );
    }
  }

  Future<void> _simulateAlert() async {
    try {
      final alert = await ref.read(careRepositoryProvider).simulateAlert();
      if (!mounted) return;
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black,
        pageBuilder: (_, _, _) => RiskAlertOverlay(alert: alert),
      );
    } catch (_) {
      if (!mounted) return;
      context.go('/alerts');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authStateProvider).profile;
    final firstName = (profile?.fullName ?? 'أحمد محمد').split(' ').first;
    return Scaffold(
      body: SafePulseBackground(
        child: RefreshIndicator(
          onRefresh: _load,
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    const SafePulseBrandHeader(),
                    const SizedBox(height: 10),
                    Text(
                      'مرحباً، $firstName',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: SafePulseColors.statusCaution,
                        ),
                        const SizedBox(width: 6),
                        Text('${profile?.motivationalStars ?? 0} نجمة تحفيزية'),
                      ],
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        error!,
                        style: const TextStyle(
                          color: SafePulseColors.statusCritical,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (routine != null) _routineCard(routine!),
                    const SizedBox(height: 12),
                    GlassCard(
                      onTap: _simulateAlert,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.monitor_heart_rounded,
                            color: SafePulseColors.statusCritical,
                            size: 34,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'نبضك اليوم',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  'اضغط لفتح تجربة التنبيه المبكر',
                                  style: TextStyle(
                                    color: SafePulseColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${doses?.adherencePercent ?? 0}%',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (routine != null)
                      GlassCard(
                        onTap: _addWater,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.water_drop_rounded,
                              color: SafePulseColors.secondaryAqua,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'الماء: ${routine!.waterCups} / ${routine!.waterTarget} أكواب',
                              ),
                            ),
                            const Icon(Icons.add_circle_outline_rounded),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (doses?.doses.isNotEmpty == true) ...[
                      GlassCard(
                        onTap: () => context.go('/schedule'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الدواء القادم',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${doses!.doses.first.scheduledTime} — ${doses!.doses.first.medicationName}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (appointments.isNotEmpty)
                      GlassCard(
                        onTap: () => context.go('/schedule'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الموعد القادم',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(appointments.first.placeName),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _routineCard(RoutineDto routine) {
    final progress =
        ((routine.waterCups / routine.waterTarget +
                    routine.stepsCount / routine.stepsTarget +
                    routine.activeMinutes / routine.activeTarget) /
                3)
            .clamp(0.0, 1.0);
    return GlassCard(
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  color: SafePulseColors.primaryMint,
                  backgroundColor: SafePulseColors.surfaceElevated,
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تقدم روتين اليوم',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text('🚶 ${routine.stepsCount}/${routine.stepsTarget} خطوة'),
                Text(
                  '⏱️ ${routine.activeMinutes}/${routine.activeTarget} دقيقة',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
