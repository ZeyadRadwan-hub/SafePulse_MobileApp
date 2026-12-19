import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'core/routing/app_router.dart';
import 'core/theme/safepulse_theme.dart';
import 'l10n/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: SafePulseApp()));
}

class SafePulseApp extends ConsumerWidget {
  const SafePulseApp({super.key, this.allowRuntimeFontFetching = true});

  final bool allowRuntimeFontFetching;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'SafePulse',
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: SafePulseTheme.build(
        locale: locale,
        allowRuntimeFontFetching: allowRuntimeFontFetching,
      ),
      routerConfig: router,
    );
  }
}
