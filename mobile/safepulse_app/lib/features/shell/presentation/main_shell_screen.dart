import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/theme/safepulse_theme.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/safepulse_logo.dart';
import '../../../l10n/app_localizations.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: SafePulseColors.backgroundTop.withValues(alpha: 0.96),
          border: const Border(
            top: BorderSide(color: SafePulseColors.glassBorder),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          backgroundColor: Colors.transparent,
          indicatorColor: SafePulseColors.primaryMint.withValues(alpha: 0.18),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(
                Icons.home_rounded,
                color: SafePulseColors.primaryMint,
              ),
              label: l10n.tabHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.medical_information_outlined),
              selectedIcon: const Icon(
                Icons.medical_information_rounded,
                color: SafePulseColors.primaryMint,
              ),
              label: l10n.tabSymptoms,
            ),
            NavigationDestination(
              icon: const Icon(Icons.location_on_outlined),
              selectedIcon: const Icon(
                Icons.location_on_rounded,
                color: SafePulseColors.primaryMint,
              ),
              label: l10n.tabMap,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(
                Icons.calendar_month_rounded,
                color: SafePulseColors.primaryMint,
              ),
              label: l10n.tabSchedule,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(
                Icons.person_rounded,
                color: SafePulseColors.primaryMint,
              ),
              label: l10n.tabProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class TabPlaceholderView extends StatelessWidget {
  const TabPlaceholderView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.disclaimer,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? disclaimer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafePulseBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SafePulseBrandHeader(),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(icon, size: 52, color: SafePulseColors.primaryMint),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: SafePulseColors.textSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (disclaimer != null) ...[
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 16,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: SafePulseColors.secondaryAqua,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          disclaimer!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: SafePulseColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ProfilePreviewTab extends ConsumerWidget {
  const ProfilePreviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStateProvider);
    final profile = auth.profile;
    final lang = ref.watch(localeProvider).languageCode;

    return Scaffold(
      body: SafePulseBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafePulseBrandHeader(subtitle: l10n.brandSubtitle),
              const SizedBox(height: 20),
              if (profile != null) ...[
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: SafePulseColors.primaryMint
                                .withValues(alpha: 0.2),
                            child: const Icon(
                              Icons.person_rounded,
                              size: 32,
                              color: SafePulseColors.primaryMint,
                            ),
                          ),
                          const SizedBox(width: 14),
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
                                    fontSize: 13,
                                    color: SafePulseColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  profile.carePlanTier,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: SafePulseColors.primaryMint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: SafePulseColors.statusCaution.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: SafePulseColors.statusCaution.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: SafePulseColors.statusCaution,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${profile.motivationalStars}',
                                  style: SafePulseTheme.tabularNumber(
                                    const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: SafePulseColors.statusCaution,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (profile.chronicConditions.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: profile.chronicConditions
                              .map(
                                (c) => Chip(
                                  label: Text(
                                    c.localizedName(lang),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor:
                                      SafePulseColors.surfaceElevated,
                                  side: const BorderSide(
                                    color: SafePulseColors.glassBorder,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              GlassCard(
                onTap: () => context.push('/lab-upload'),
                child: Row(
                  children: [
                    const Icon(
                      Icons.upload_file_rounded,
                      color: SafePulseColors.primaryMint,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.uploadLabTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                onTap: () {
                  final next = lang == 'ar' ? 'en' : 'ar';
                  ref
                      .read(localeProvider.notifier)
                      .setLanguage(next, syncRemote: true);
                },
                child: Row(
                  children: [
                    const Icon(
                      Icons.language_rounded,
                      color: SafePulseColors.secondaryAqua,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.switchLanguage,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      lang.toUpperCase(),
                      style: const TextStyle(
                        color: SafePulseColors.secondaryAqua,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authStateProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(
                  Icons.logout_rounded,
                  color: SafePulseColors.statusCritical,
                ),
                label: Text(
                  l10n.logout,
                  style: const TextStyle(color: SafePulseColors.statusCritical),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
