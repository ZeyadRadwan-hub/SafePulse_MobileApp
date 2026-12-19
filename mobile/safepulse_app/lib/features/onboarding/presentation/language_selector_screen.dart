import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/safepulse_logo.dart';
import '../../../l10n/app_localizations.dart';

class LanguageSelectorScreen extends ConsumerWidget {
  const LanguageSelectorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentLang = ref.watch(localeProvider).languageCode;

    return Scaffold(
      body: SafePulseBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 96,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    SafePulseBrandHeader(
                      subtitle: l10n.brandSubtitle,
                      logoSize: 44,
                    ),
                    const SizedBox(height: 28),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      borderRadius: 28,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _LangPill(
                                label: 'A  ع',
                                active: currentLang == 'ar',
                              ),
                              _LangPill(
                                label: 'EN  ع',
                                active: currentLang == 'en',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: SafePulseColors.primaryMint.withValues(
                                alpha: 0.14,
                              ),
                              border: Border.all(
                                color: SafePulseColors.primaryMint,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.language_rounded,
                              size: 46,
                              color: SafePulseColors.primaryMint,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      l10n.chooseLanguageTitle,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.chooseLanguageSubtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: SafePulseColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    _LanguageOptionCard(
                      title: l10n.arabicLabel,
                      subtitle: l10n.arabicSubLabel,
                      selected: currentLang == 'ar',
                      onTap: () =>
                          ref.read(localeProvider.notifier).setLanguage('ar'),
                    ),
                    const SizedBox(height: 14),
                    _LanguageOptionCard(
                      title: l10n.englishLabel,
                      subtitle: l10n.englishSubLabel,
                      selected: currentLang == 'en',
                      onTap: () =>
                          ref.read(localeProvider.notifier).setLanguage('en'),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const SizedBox(height: 24),
                    MintGradientButton(
                      label: l10n.continueBtn,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () async {
                        await ref
                            .read(localeProvider.notifier)
                            .setLanguage(currentLang);
                        if (context.mounted) {
                          context.go('/welcome');
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.termsAgreement,
                      style: const TextStyle(
                        fontSize: 12,
                        color: SafePulseColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? SafePulseColors.primaryMint.withValues(alpha: 0.2)
            : SafePulseColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active
              ? SafePulseColors.primaryMint
              : SafePulseColors.glassBorder,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: active
              ? SafePulseColors.primaryMint
              : SafePulseColors.textSecondary,
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            gradient: selected ? SafePulseColors.primaryButtonGradient : null,
            color: selected
                ? null
                : SafePulseColors.surfaceCard.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? SafePulseColors.primaryMint
                  : SafePulseColors.glassBorder,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? SafePulseColors.textDark
                    : SafePulseColors.textSecondary,
                size: 26,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? SafePulseColors.textDark
                            : SafePulseColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: selected
                            ? SafePulseColors.textDark.withValues(alpha: 0.78)
                            : SafePulseColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.85)
                      : SafePulseColors.surfaceElevated,
                ),
                child: Icon(
                  Icons.public_rounded,
                  color: selected
                      ? SafePulseColors.textDark
                      : SafePulseColors.primaryMint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
