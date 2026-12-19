// ignore_for_file: curly_braces_in_flow_control_structures
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/auth_and_core_dtos.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../alerts/presentation/risk_alert_overlay.dart';

class SymptomsScreen extends ConsumerStatefulWidget {
  const SymptomsScreen({super.key});
  @override
  ConsumerState<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends ConsumerState<SymptomsScreen> {
  final controller = TextEditingController();
  List<SymptomLogDto> history = [];
  final tags = <String>{};
  String duration = 'today';
  String severity = 'Moderate';
  bool loading = true, submitting = false, showAll = false;
  SymptomLogDto? result;
  String? loadError;

  static const common = ['صداع', 'سعال', 'حمى', 'غثيان', 'إرهاق'];
  static const all = [
    'ألم في البطن',
    'سعال',
    'حمى',
    'صداع',
    'إرهاق',
    'ألم صدر',
    'دوخة',
    'غثيان',
    'ضيق تنفس',
    'التهاب حلق',
    'أخرى',
  ];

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
      history = await ref.read(careRepositoryProvider).symptoms();
    } catch (_) {
      if (mounted) {
        setState(
          () => loadError = 'تعذر تحميل الأعراض. تحقق من الاتصال بالخادم.',
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _submit() async {
    if (controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب وصفاً مختصراً للأعراض')),
      );
      return;
    }
    setState(() => submitting = true);
    try {
      final dto = await ref.read(careRepositoryProvider).createSymptom({
        'description': controller.text.trim(),
        'selectedTags': tags.toList(),
        'durationCode': duration,
        'severityLevel': severity,
      });
      if (!mounted) return;
      setState(() => result = dto);
      await _load();
      if (dto.triggeredAlertId != null) {
        final alerts = await ref.read(careRepositoryProvider).alerts();
        final alert = alerts
            .where((e) => e.id == dto.triggeredAlertId)
            .firstOrNull;
        if (alert != null && mounted) {
          await showGeneralDialog<void>(
            context: context,
            barrierDismissible: false,
            barrierColor: Colors.black,
            pageBuilder: (_, _, _) => RiskAlertOverlay(alert: alert),
          );
        }
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر تسجيل الأعراض')));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleTags = showAll ? all : common;
    return Scaffold(
      body: SafePulseBackground(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              const Text(
                'الأعراض',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: controller,
                      maxLength: 500,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'اشرح الأعراض باختصار',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: visibleTags.map((tag) {
                        final selected = tags.contains(tag);
                        return FilterChip(
                          selected: selected,
                          label: Text(tag),
                          onSelected: (v) => setState(
                            () => v ? tags.add(tag) : tags.remove(tag),
                          ),
                        );
                      }).toList(),
                    ),
                    TextButton(
                      onPressed: () => setState(() => showAll = !showAll),
                      child: Text(showAll ? 'عرض أقل' : 'عرض الكل'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'المدة',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: const [
                        'today',
                        '1_day',
                        '2_3_days',
                        'week_plus',
                      ].map((_) => SizedBox.shrink()).toList(),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('اليوم'),
                          selected: duration == 'today',
                          onSelected: (_) => setState(() => duration = 'today'),
                        ),
                        ChoiceChip(
                          label: const Text('يوم'),
                          selected: duration == '1_day',
                          onSelected: (_) => setState(() => duration = '1_day'),
                        ),
                        ChoiceChip(
                          label: const Text('2–3 أيام'),
                          selected: duration == '2_3_days',
                          onSelected: (_) =>
                              setState(() => duration = '2_3_days'),
                        ),
                        ChoiceChip(
                          label: const Text('أكثر من أسبوع'),
                          selected: duration == 'week_plus',
                          onSelected: (_) =>
                              setState(() => duration = 'week_plus'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'الشدة',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('خفيف'),
                          selected: severity == 'Mild',
                          onSelected: (_) => setState(() => severity = 'Mild'),
                        ),
                        ChoiceChip(
                          label: const Text('متوسط'),
                          selected: severity == 'Moderate',
                          onSelected: (_) =>
                              setState(() => severity = 'Moderate'),
                        ),
                        ChoiceChip(
                          label: const Text('شديد'),
                          selected: severity == 'Severe',
                          onSelected: (_) =>
                              setState(() => severity = 'Severe'),
                        ),
                      ],
                    ),
                    if (!kIsWeb)
                      TextButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'التسجيل الصوتي متاح في الخطوة التالية لكنه غير مدعوم بهذا الجهاز حالياً',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.mic_rounded),
                        label: const Text('إرفاق تسجيل صوتي'),
                      ),
                    const SizedBox(height: 10),
                    MintGradientButton(
                      label: 'ابحث عن طبيب مناسب',
                      onPressed: submitting ? null : _submit,
                      isLoading: submitting,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                child: Text(
                  'هذه الأداة للاسترشاد فقط ولا تغني عن استشارة الطبيب. إذا كانت حالتك طارئة اتصل بالإسعاف فوراً.',
                  style: const TextStyle(
                    color: SafePulseColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
              if (result != null) ...[
                const SizedBox(height: 12),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'التخصص المقترح: ${result!.recommendedSpecialtyAr}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        result!.guidanceMessageAr,
                        style: const TextStyle(
                          color: SafePulseColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => context.go('/map'),
                        child: const Text('انتقل إلى الخريطة'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Text(
                'سجل الأعراض',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (loading)
                const Center(child: CircularProgressIndicator())
              else if (loadError != null)
                GlassCard(
                  child: Text(
                    loadError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SafePulseColors.statusCritical,
                    ),
                  ),
                )
              else if (history.isEmpty)
                const GlassCard(
                  child: Text(
                    'لسه ما سجلتش أي أعراض — ابدأ دلوقتي واطمن على صحتك',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...history.map(
                  (e) => GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.description,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${e.triageRiskLevel.apiValue} • ${e.recommendedSpecialtyAr}',
                          style: const TextStyle(
                            color: SafePulseColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
