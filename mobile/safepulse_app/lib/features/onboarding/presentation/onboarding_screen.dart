import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/safepulse_colors.dart';
import '../../../core/theme/safepulse_theme.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/safepulse_logo.dart';
import '../../../l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < 4) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go('/register');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    final slides = [
      _SlideData(
        icon: Icons.medical_services_rounded,
        title: l10n.onboarding1Title,
        description: l10n.onboarding1Desc,
        highlights: isAr
            ? ['حمى • صداع • ألم في البطن', 'اطمئن، أنا هنا لمساعدتك']
            : [
                'Fever • Headache • Abdominal Pain',
                'Stay calm, we guide your next step',
              ],
      ),
      _SlideData(
        icon: Icons.local_hospital_rounded,
        title: l10n.onboarding2Title,
        description: l10n.onboarding2Desc,
        highlights: isAr
            ? ['مستشفى الملك فهد • 1.2 كم • مفتوح الآن', 'طوارئ 24 ساعة']
            : [
                'King Fahad Hospital • 1.2 km • Open Now',
                '24h Emergency Access',
              ],
      ),
      _SlideData(
        icon: Icons.event_available_rounded,
        title: l10n.onboarding3Title,
        description: l10n.onboarding3Desc,
        highlights: isAr
            ? [
                'تنبيه تلقائي قبل الموعد بـ 30 دقيقة',
                'تذكير ذكي بمواعيد الدواء',
              ]
            : [
                'Auto reminder 30 min before visits',
                'Smart medication schedules',
              ],
      ),
      _SlideData(
        icon: Icons.directions_run_rounded,
        title: l10n.onboarding4Title,
        description: l10n.onboarding4Desc,
        highlights: isAr
            ? ['8 أكواب ماء يومياً', '10,000 خطوة يومياً • تمارين 30 دقيقة']
            : ['8 cups of water daily', '10,000 steps daily • 30 min activity'],
      ),
      _SlideData(
        icon: Icons.folder_shared_rounded,
        title: l10n.onboarding5Title,
        description: l10n.onboarding5Desc,
        highlights: isAr
            ? ['HbA1c  5.6% ✓', 'سجلاتك الطبية وتحاليلك في مكان آمن']
            : ['HbA1c  5.6% ✓', 'Your labs & records encrypted in one vault'],
      ),
    ];

    return Scaffold(
      body: SafePulseBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SafePulseBrandHeader(logoSize: 34),
                  TextButton(
                    onPressed: () => context.go('/register'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                    ),
                    child: Text(
                      l10n.skip,
                      style: const TextStyle(
                        color: SafePulseColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Standardized 5-step progress dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: active ? 28 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: active
                          ? SafePulseColors.primaryMint
                          : SafePulseColors.glassBorderStrong,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Text(
                '${_index + 1} / 5',
                style: SafePulseTheme.tabularNumber(
                  const TextStyle(
                    fontSize: 13,
                    color: SafePulseColors.primaryMint,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: slides.length,
                  onPageChanged: (v) => setState(() => _index = v),
                  itemBuilder: (context, i) =>
                      _OnboardingSlideView(slide: slides[i]),
                ),
              ),
              const SizedBox(height: 12),
              MintGradientButton(
                label: _index == 4 ? l10n.startNow : l10n.next,
                icon: _index == 4
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: _next,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.icon,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<String> highlights;
}

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GlassCard(
            padding: const EdgeInsets.all(24),
            borderRadius: 28,
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        SafePulseColors.primaryMint.withValues(alpha: 0.28),
                        SafePulseColors.secondaryAqua.withValues(alpha: 0.16),
                      ],
                    ),
                    border: Border.all(
                      color: SafePulseColors.primaryMint,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    slide.icon,
                    size: 48,
                    color: SafePulseColors.primaryMint,
                  ),
                ),
                const SizedBox(height: 20),
                ...slide.highlights.map(
                  (h) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: SafePulseColors.surfaceElevated.withValues(
                        alpha: 0.9,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: SafePulseColors.glassBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: SafePulseColors.primaryMint,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            h,
                            style: SafePulseTheme.tabularNumber(
                              const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            slide.title,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            slide.description,
            style: const TextStyle(
              fontSize: 15,
              color: SafePulseColors.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
