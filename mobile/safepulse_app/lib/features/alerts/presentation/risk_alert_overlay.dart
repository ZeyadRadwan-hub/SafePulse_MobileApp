// ignore_for_file: curly_braces_in_flow_control_structures, use_build_context_synchronously
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/care_dtos.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';

class RiskAlertOverlay extends ConsumerStatefulWidget {
  const RiskAlertOverlay({super.key, required this.alert});
  final RiskAlertDto alert;
  @override
  ConsumerState<RiskAlertOverlay> createState() => _RiskAlertOverlayState();
}

class _RiskAlertOverlayState extends ConsumerState<RiskAlertOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController pulse;
  @override
  void initState() {
    super.initState();
    pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  Future<void> acknowledge() async {
    await ref.read(careRepositoryProvider).acknowledgeAlert(widget.alert.id);
    if (mounted) context.go('/map');
  }

  Future<void> dismiss() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تجاهل التنبيه؟'),
        content: const Text('هل أنت متأكد أنك تريد تجاهل هذا التنبيه؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تجاهل'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(careRepositoryProvider).dismissAlert(widget.alert.id);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final reasons = widget.alert.reasons.isNotEmpty
        ? widget.alert.reasons
        : [
            {
              'titleAr': 'نبض القلب مرتفع',
              'detailAr': 'تم تسجيل نبض أعلى من المعتاد لفترة.',
            },
            {
              'titleAr': 'نشاط غير معتاد',
              'detailAr': 'لاحظنا تغييراً في نشاطك الأخير.',
            },
            {
              'titleAr': 'استمرار لفترة',
              'detailAr': 'التنبيه استمر أكثر من 10 دقائق.',
            },
          ];
    return Scaffold(
      backgroundColor: const Color(0xFF07111F),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'خطر لازم تكشف',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              const Text(
                'التطبيق ده مش دكتور • ده بس تنبيه وهنت • تنبيه مبكر من بياناتك مش تشخيص طبي.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: SafePulseColors.statusCritical,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              AnimatedBuilder(
                animation: pulse,
                builder: (_, _) => Container(
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: SafePulseColors.statusCritical.withValues(
                          alpha: 0.14 + pulse.value * 0.18,
                        ),
                        blurRadius: 34,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    painter: _EcgPainter(pulse.value),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${widget.alert.heartRateBpm}',
                            style: const TextStyle(
                              fontSize: 54,
                              fontWeight: FontWeight.w900,
                              color: SafePulseColors.statusCritical,
                            ),
                          ),
                          const Text(
                            'BPM',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...reasons.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    borderColor: SafePulseColors.statusCritical.withValues(
                      alpha: 0.28,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: SafePulseColors.statusCritical,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r['titleAr'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                r['detailAr'] ?? '',
                                style: const TextStyle(
                                  color: SafePulseColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              MintGradientButton(
                label: 'اتصل بالإسعاف',
                icon: Icons.phone_in_talk_rounded,
                onPressed: () async {
                  final uri = Uri.parse('tel:123');
                  if (!await launchUrl(uri)) {
                    if (mounted)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('الاتصال غير متاح على هذا الجهاز'),
                        ),
                      );
                  }
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: acknowledge,
                child: const Text('فهمت، هتابع صحتي'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: dismiss,
                child: const Text(
                  'تجاهل التنبيه',
                  style: TextStyle(color: SafePulseColors.statusCritical),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EcgPainter extends CustomPainter {
  _EcgPainter(this.phase);
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SafePulseColors.statusCritical
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final path = Path();
    for (double x = 0; x <= size.width; x += 4) {
      final y =
          size.height * 0.5 + sin((x / size.width * 6 * pi) + phase * pi) * 12;
      if (x == 0)
        path.moveTo(x, y);
      else
        path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EcgPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
