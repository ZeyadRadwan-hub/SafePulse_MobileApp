import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/safepulse_logo.dart';
import '../../../l10n/app_localizations.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafePulseBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SafePulseBrandHeader(subtitle: l10n.brandTagline),
                  IconButton(
                    onPressed: () => context.go('/language'),
                    icon: const Icon(
                      Icons.language_rounded,
                      color: SafePulseColors.primaryMint,
                    ),
                    tooltip: l10n.chooseLanguageTitle,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 28,
                child: Column(
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runAlignment: WrapAlignment.spaceBetween,
                      runSpacing: 10,
                      spacing: 10,
                      children: [
                        _FeatureBadge(
                          icon: Icons.mic_rounded,
                          label: l10n.badgeVoiceSafe,
                        ),
                        _FeatureBadge(
                          icon: Icons.monitor_heart_rounded,
                          label: l10n.badgePulseTracking,
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: SafePulseLogo(size: 108),
                    ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runAlignment: WrapAlignment.spaceBetween,
                      runSpacing: 10,
                      spacing: 10,
                      children: [
                        _FeatureBadge(
                          icon: Icons.verified_user_rounded,
                          label: l10n.badgePrivacyProtected,
                        ),
                        _FeatureBadge(
                          icon: Icons.notifications_active_rounded,
                          label: l10n.badgeAlertNeeded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text(
                l10n.welcomeTitle,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.welcomeSubtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: SafePulseColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _TrustMini(
                      icon: Icons.schedule_rounded,
                      label: l10n.trustAnytime,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TrustMini(
                      icon: Icons.shield_outlined,
                      label: l10n.trustSecure,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TrustMini(
                      icon: Icons.bar_chart_rounded,
                      label: l10n.trustAccurate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              MintGradientButton(
                label: l10n.startRegistration,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => context.go('/onboarding'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.go('/login'),
                  child: Text(l10n.loginCta, textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.termsAgreement,
                style: const TextStyle(
                  fontSize: 11,
                  color: SafePulseColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  const _FeatureBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: SafePulseColors.surfaceElevated.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SafePulseColors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: SafePulseColors.primaryMint),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TrustMini extends StatelessWidget {
  const _TrustMini({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      borderRadius: 14,
      child: Column(
        children: [
          Icon(icon, size: 20, color: SafePulseColors.secondaryAqua),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: SafePulseColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
