import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
// ignore_for_file: curly_braces_in_flow_control_structures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/care_dtos.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});
  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  int segment = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafePulseBackground(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'جدولي',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('المواعيد')),
                  ButtonSegment(value: 1, label: Text('الأدوية والالتزام')),
                  ButtonSegment(value: 2, label: Text('الروتين والوجبات')),
                  ButtonSegment(value: 3, label: Text('التأهيل والتمارين')),
                ],
                selected: {segment},
                onSelectionChanged: (v) => setState(() => segment = v.first),
              ),
            ),
          ),
          Expanded(
            child: [
              const _AppointmentsTab(),
              const _AdherenceTab(),
              const _RoutineMealsTab(),
              const _RehabTab(),
            ][segment],
          ),
        ],
      ),
    ),
  );
}

class _AppointmentsTab extends ConsumerStatefulWidget {
  const _AppointmentsTab();
  @override
  ConsumerState<_AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends ConsumerState<_AppointmentsTab> {
  List<AppointmentDto> appointments = [];
  bool loading = true;
  String? loadError;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      appointments = await ref.read(careRepositoryProvider).appointments();
    } catch (_) {
      if (mounted) {
        setState(
          () => loadError = 'تعذر تحميل المواعيد. تحقق من الاتصال بالخادم.',
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _add() async {
    final place = TextEditingController(text: 'مستشفى النيل التخصصي');
    final doctor = TextEditingController();
    final specialty = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SafePulseColors.surfaceCard,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 18,
          right: 18,
          top: 18,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: place,
              decoration: const InputDecoration(labelText: 'اسم المكان'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: doctor,
              decoration: const InputDecoration(labelText: 'الطبيب'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: specialty,
              decoration: const InputDecoration(labelText: 'التخصص'),
            ),
            const SizedBox(height: 12),
            MintGradientButton(
              label: 'حفظ الموعد',
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await ref.read(careRepositoryProvider).createAppointment({
      'placeName': place.text.trim(),
      'doctorName': doctor.text.trim(),
      'specialty': specialty.text.trim(),
      'scheduledAtUtc': DateTime.now()
          .add(const Duration(days: 1))
          .toUtc()
          .toIso8601String(),
      'reminderMinutesBefore': 30,
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MintGradientButton(
          label: 'تسجيل موعد',
          icon: Icons.add_rounded,
          onPressed: _add,
        ),
        const SizedBox(height: 12),
        GlassCard(child: const Text('حافظ على أدويتك في مكان بارد وجاف')),
        const SizedBox(height: 12),
        if (loading)
          const Center(child: CircularProgressIndicator())
        else if (loadError != null)
          GlassCard(
            child: Text(
              loadError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SafePulseColors.statusCritical),
            ),
          )
        else if (appointments.isEmpty)
          const GlassCard(
            child: Text(
              'لا توجد مواعيد قادمة حالياً',
              textAlign: TextAlign.center,
            ),
          )
        else
          ...appointments.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                onTap: () async {
                  await ref
                      .read(careRepositoryProvider)
                      .deleteAppointment(a.id);
                  await _load();
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.placeName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      a.doctorName ?? '',
                      style: const TextStyle(
                        color: SafePulseColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _AdherenceTab extends ConsumerStatefulWidget {
  const _AdherenceTab();
  @override
  ConsumerState<_AdherenceTab> createState() => _AdherenceTabState();
}

class _AdherenceTabState extends ConsumerState<_AdherenceTab> {
  TodayDosesDto? doses;
  List<Map<String, dynamic>> weekly = [];
  bool loading = true;
  String? loadError;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final care = ref.read(careRepositoryProvider);
      final r = await Future.wait([care.todayDoses(), care.weeklySummary()]);
      doses = r[0] as TodayDosesDto;
      weekly = r[1] as List<Map<String, dynamic>>;
    } catch (_) {
      if (mounted) {
        setState(
          () => loadError =
              'تعذر تحميل الالتزام بالأدوية. تحقق من الاتصال بالخادم.',
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _take(DoseDto dose) async {
    await ref.read(careRepositoryProvider).takeDose(dose.id);
    await ref.read(authStateProvider.notifier).initializeSession();
    await _load();
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شاطر! أحسنت! تم تسجيل الجرعة بنجاح')),
      );
  }

  Future<void> _alarm([DoseDto? dose]) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      pageBuilder: (_, _, _) => _MedicationAlarm(dose: dose),
    );
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (loading)
          const Center(child: CircularProgressIndicator())
        else if (loadError != null)
          GlassCard(
            child: Text(
              loadError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SafePulseColors.statusCritical),
            ),
          )
        else if (doses != null) ...[
          GlassCard(
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  height: 110,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: doses!.adherencePercent / 100,
                        strokeWidth: 9,
                        color: SafePulseColors.primaryMint,
                      ),
                      Text(
                        '${doses!.adherencePercent}%',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الالتزام اليوم',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${doses!.takenCount} من ${doses!.totalCount} جرعات',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          MintGradientButton(
            label: 'اختبار المنبه',
            icon: Icons.notifications_active_rounded,
            onPressed: () => _alarm(
              doses?.doses
                  .where((d) => d.status.apiValue == 'Pending')
                  .firstOrNull,
            ),
          ),
          const SizedBox(height: 12),
          ...doses!.doses.map(
            (d) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.medicationName,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${d.scheduledTime} • ${d.dosageNote}',
                            style: const TextStyle(
                              color: SafePulseColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: d.status.apiValue == 'Taken'
                          ? null
                          : () => _take(d),
                      child: Text(
                        d.status.apiValue == 'Taken' ? 'تم' : 'تأكيد',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          GlassCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'نشاطك هذا الأسبوع',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 100,
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(weekly.length, (i) {
                        final v =
                            (weekly[i]['adherencePercent'] as num?)
                                ?.toDouble() ??
                            0;
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: v,
                              color: SafePulseColors.primaryMint,
                              width: 14,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _RoutineMealsTab extends ConsumerStatefulWidget {
  const _RoutineMealsTab();
  @override
  ConsumerState<_RoutineMealsTab> createState() => _RoutineMealsTabState();
}

class _RoutineMealsTabState extends ConsumerState<_RoutineMealsTab> {
  RoutineDto? routine;
  List<MealDto> meals = [];
  bool loading = true;
  String? loadError;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final care = ref.read(careRepositoryProvider);
      final r = await Future.wait([care.routine(), care.meals()]);
      routine = r[0] as RoutineDto;
      meals = r[1] as List<MealDto>;
    } catch (_) {
      if (mounted) {
        setState(
          () => loadError =
              'تعذر تحميل الروتين والوجبات. تحقق من الاتصال بالخادم.',
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (loadError != null)
            GlassCard(
              child: Text(
                loadError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: SafePulseColors.statusCritical),
              ),
            )
          else if (routine != null) ...[
            GlassCard(
              child: Column(
                children: [
                  const Text(
                    'روتين اليوم',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(
                      routine!.waterTarget,
                      (i) => IconButton(
                        onPressed: () async {
                          await ref.read(careRepositoryProvider).patchRoutine({
                            'waterCups': i + 1,
                          });
                          await _load();
                        },
                        icon: Icon(
                          i < routine!.waterCups
                              ? Icons.water_drop_rounded
                              : Icons.water_drop_outlined,
                          color: SafePulseColors.secondaryAqua,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () async {
                      await ref.read(careRepositoryProvider).patchRoutine({
                        'stepsCount': routine!.stepsCount + 500,
                      });
                      await _load();
                    },
                    child: Text(
                      ' +500 خطوة • ${routine!.stepsCount}/${routine!.stepsTarget}',
                    ),
                  ),
                  SwitchListTile(
                    value: routine!.reminderEnabled,
                    title: const Text('تذكير صحي'),
                    onChanged: (value) async {
                      await ref.read(careRepositoryProvider).patchRoutine({
                        'reminderEnabled': value,
                      });
                      await _load();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الوجبات اليومية',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  ...meals.map(
                    (meal) => CheckboxListTile(
                      value: meal.isCompleted,
                      title: Text(meal.titleAr),
                      subtitle: Text(
                        '${meal.calories} kcal • بروتين ${meal.proteinGrams}g • ألياف ${meal.fiberGrams}g',
                      ),
                      onChanged: (_) async {
                        await ref
                            .read(careRepositoryProvider)
                            .toggleMeal(meal.id);
                        await _load();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const GlassCard(
              child: Text(
                'اشرب كوب ماء قبل كل وجبة بـ 15 دقيقة لتحسين الترطيب والهضم',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RehabTab extends ConsumerStatefulWidget {
  const _RehabTab();
  @override
  ConsumerState<_RehabTab> createState() => _RehabTabState();
}

class _RehabTabState extends ConsumerState<_RehabTab> {
  RehabDto? rehab;
  String category = 'الكل';
  bool loading = true;
  String? loadError;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      rehab = await ref.read(careRepositoryProvider).rehab();
    } catch (_) {
      if (mounted) {
        setState(
          () => loadError =
              'تعذر تحميل التمارين التأهيلية. تحقق من الاتصال بالخادم.',
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _toggle(RehabExerciseDto e) async {
    await ref.read(careRepositoryProvider).toggleRehab(e.id);
    await ref.read(authStateProvider.notifier).initializeSession();
    await _load();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (loading)
          const Center(child: CircularProgressIndicator())
        else if (loadError != null)
          GlassCard(
            child: Text(
              loadError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SafePulseColors.statusCritical),
            ),
          )
        else if (rehab != null) ...[
          LinearProgressIndicator(
            value: rehab!.completionPercent / 100,
            minHeight: 10,
            color: SafePulseColors.primaryMint,
          ),
          const SizedBox(height: 6),
          Text(
            '${rehab!.completedCount}/${rehab!.totalCount} تمارين — ${rehab!.completionPercent}%',
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['الكل', 'مشي', 'مرونة', 'قوة', 'تمارين تنفس']
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: category == c,
                        onSelected: (_) => setState(() => category = c),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 10),
          MintGradientButton(
            label: 'بدء التمرين التالي',
            icon: Icons.play_arrow_rounded,
            onPressed: () async {
              final exercise = rehab!.exercises.firstWhere(
                (e) => !e.isCompleted,
                orElse: () => rehab!.exercises.first,
              );
              await showGeneralDialog<void>(
                context: context,
                barrierDismissible: false,
                barrierColor: Colors.black54,
                pageBuilder: (_, _, _) => _ExerciseTimer(
                  exercise: exercise,
                  onComplete: () => _toggle(exercise),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          ...rehab!.exercises.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                onTap: () => _toggle(e),
                child: Row(
                  children: [
                    Icon(
                      e.isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.fitness_center_rounded,
                      color: e.isCompleted
                          ? SafePulseColors.statusHealthy
                          : SafePulseColors.secondaryAqua,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        e.titleAr,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text('${e.durationMinutes} د'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _ExerciseTimer extends StatefulWidget {
  const _ExerciseTimer({required this.exercise, required this.onComplete});
  final RehabExerciseDto exercise;
  final Future<void> Function() onComplete;
  @override
  State<_ExerciseTimer> createState() => _ExerciseTimerState();
}

class _ExerciseTimerState extends State<_ExerciseTimer> {
  late int remaining;
  Timer? timer;
  bool paused = false;
  @override
  void initState() {
    super.initState();
    remaining = widget.exercise.durationMinutes * 60;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!paused && remaining > 0) setState(() => remaining--);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black87,
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.exercise.titleAr,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            Text(
              '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
              style: const TextStyle(
                fontSize: 58,
                fontFeatures: [FontFeature.tabularFigures()],
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => setState(() => paused = !paused),
              child: Text(paused ? 'استئناف' : 'إيقاف مؤقت'),
            ),
            const SizedBox(height: 8),
            MintGradientButton(
              label: 'إكمال التمرين',
              onPressed: () async {
                await widget.onComplete();
                if (mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _MedicationAlarm extends ConsumerWidget {
  const _MedicationAlarm({this.dose});
  final DoseDto? dose;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    backgroundColor: const Color(0xFF07111F),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.notifications_active_rounded,
              size: 86,
              color: SafePulseColors.primaryMint,
            ),
            const SizedBox(height: 12),
            const Text(
              '09:00',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 54,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'حان وقت أخذ الدواء الآن — المنبه يرن الآن',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              dose == null
                  ? 'بنادول Panadol 500mg — جرعة واحدة'
                  : '${dose!.medicationName} — ${dose!.dosageNote}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 24),
            MintGradientButton(
              label: 'أنا خدته',
              onPressed: () async {
                if (dose != null)
                  await ref.read(careRepositoryProvider).takeDose(dose!.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () async {
                if (dose != null)
                  await ref
                      .read(careRepositoryProvider)
                      .snoozeDose(dose!.id, 10);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('تأجيل المنبه (بعد 10 دقائق)'),
            ),
          ],
        ),
      ),
    ),
  );
}
