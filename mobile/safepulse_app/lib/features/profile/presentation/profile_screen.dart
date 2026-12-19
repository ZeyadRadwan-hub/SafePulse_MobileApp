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

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  List<LabReportDetailDto> labs = [];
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
      labs = await ref.read(careRepositoryProvider).labs();
    } catch (_) {
      if (mounted) {
        setState(
          () => loadError = 'تعذر تحميل التحاليل. تحقق من الاتصال بالخادم.',
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _edit(ProfileDto profile) async {
    final name = TextEditingController(text: profile.fullName);
    final age = TextEditingController(text: profile.age?.toString() ?? '');
    final blood = TextEditingController(text: profile.bloodType ?? '');
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SafePulseColors.surfaceCard,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 18,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'الاسم الكامل'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: age,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'العمر'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: blood,
              decoration: const InputDecoration(labelText: 'فصيلة الدم'),
            ),
            const SizedBox(height: 12),
            MintGradientButton(
              label: 'حفظ',
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final updated = await ref.read(careRepositoryProvider).updateProfile({
      'fullName': name.text.trim(),
      'age': int.tryParse(age.text),
      'bloodType': blood.text.trim(),
      'dateOfBirth': profile.dateOfBirth,
      'lastDonationDate': profile.lastDonationDate,
    });
    ref.read(authStateProvider.notifier).setAuthenticatedProfile(updated);
  }

  Future<void> _conditions(ProfileDto profile) async {
    final catalog = await ref
        .read(authRepositoryProvider)
        .getChronicConditionCatalog();
    final selected = profile.chronicConditions.map((e) => e.code).toSet();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: SafePulseColors.surfaceCard,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'الأمراض المزمنة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...catalog.map(
                    (c) => FilterChip(
                      label: Text(c.nameAr),
                      selected: selected.contains(c.code),
                      onSelected: (v) => setSheet(() {
                        if (v) {
                          selected.remove('none');
                          selected.add(c.code);
                        } else {
                          selected.remove(c.code);
                        }
                      }),
                    ),
                  ),
                  FilterChip(
                    label: const Text('لا يوجد'),
                    selected: selected.contains('none'),
                    onSelected: (v) => setSheet(() {
                      if (v) {
                        selected.clear();
                        selected.add('none');
                      } else {
                        selected.remove('none');
                      }
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              MintGradientButton(
                label: 'حفظ',
                onPressed: () async {
                  final updated = await ref
                      .read(careRepositoryProvider)
                      .updateConditions(selected.toList());
                  ref
                      .read(authStateProvider.notifier)
                      .setAuthenticatedProfile(updated);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  void _labSheet(LabReportDetailDto lab) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SafePulseColors.surfaceCard,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    lab.labName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (lab.isDemoParsed) const Chip(label: Text('DemoParsed')),
              ],
            ),
            const SizedBox(height: 10),
            ...lab.metrics.map(
              (m) => GlassCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(child: Text(m.nameAr)),
                    Text(
                      '${m.valueText} ${m.unit}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.push('/lab-upload'),
              child: const Text('رفع تحليل جديد'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _demoAlert() async {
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
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تنبيه المحاكاة متاح في بيئة التطوير فقط'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authStateProvider).profile;
    final lang = ref.watch(localeProvider).languageCode;
    return Scaffold(
      body: SafePulseBackground(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (profile != null) ...[
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 30,
                            backgroundColor: SafePulseColors.primaryMint,
                            child: Icon(
                              Icons.person_rounded,
                              color: SafePulseColors.textDark,
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.fullName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  profile.email,
                                  style: const TextStyle(
                                    color: SafePulseColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  profile.carePlanTier,
                                  style: const TextStyle(
                                    color: SafePulseColors.primaryMint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _edit(profile),
                            icon: const Icon(Icons.edit_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GlassCard(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'العمر\n${profile.age ?? '-'} سنة',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GlassCard(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'فصيلة الدم\n${profile.bloodType ?? '-'}',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...profile.chronicConditions.map(
                            (c) => Chip(label: Text(c.localizedName(lang))),
                          ),
                          ActionChip(
                            label: const Text('+ إضافة'),
                            onPressed: () => _conditions(profile),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const Text(
                'خزنة التحاليل',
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
              else if (labs.isEmpty)
                const GlassCard(
                  child: Text(
                    'لا توجد تحاليل محفوظة حالياً',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...labs.map(
                  (lab) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      onTap: () => _labSheet(lab),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.science_rounded,
                            color: SafePulseColors.secondaryAqua,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(lab.title)),
                          if (lab.isDemoParsed)
                            const Text(
                              'DemoParsed',
                              style: TextStyle(
                                color: SafePulseColors.secondaryAqua,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              GlassCard(
                onTap: () => context.push('/lab-upload'),
                child: const Row(
                  children: [
                    Icon(Icons.upload_file_rounded),
                    SizedBox(width: 10),
                    Expanded(child: Text('رفع تحليل جديد')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                onTap: () => ref
                    .read(localeProvider.notifier)
                    .setLanguage(lang == 'ar' ? 'en' : 'ar', syncRemote: true),
                child: const Row(
                  children: [
                    Icon(Icons.language_rounded),
                    SizedBox(width: 10),
                    Expanded(child: Text('تبديل اللغة')),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GlassCard(
                onTap: _demoAlert,
                child: const Row(
                  children: [
                    Icon(Icons.monitor_heart_rounded),
                    SizedBox(width: 10),
                    Expanded(child: Text('اختبار تنبيه 128 BPM')),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (!kIsWeb)
                GlassCard(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تفعيل اختبار المنبه 09:00'),
                      ),
                    );
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.notifications_active_rounded),
                      SizedBox(width: 10),
                      Expanded(child: Text('اختبار المنبه 09:00')),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authStateProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(
                  Icons.logout_rounded,
                  color: SafePulseColors.statusCritical,
                ),
                label: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(color: SafePulseColors.statusCritical),
                ),
              ),
              const SizedBox(height: 12),
              const GlassCard(
                child: Text(
                  'هذه الأداة للاسترشاد فقط ولا تغني عن استشارة الطبيب. إذا كانت حالتك طارئة اتصل بالإسعاف فوراً.',
                  style: TextStyle(color: SafePulseColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
