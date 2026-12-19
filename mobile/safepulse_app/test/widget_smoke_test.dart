import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safepulse_app/core/theme/safepulse_theme.dart';
import 'package:safepulse_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:safepulse_app/features/onboarding/presentation/welcome_screen.dart';
import 'package:safepulse_app/l10n/app_localizations.dart';

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('ar')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: SafePulseTheme.build(
      locale: locale,
      allowRuntimeFontFetching: false,
    ),
    home: child,
  );
}

void main() {
  testWidgets(
    'WelcomeScreen renders Arabic RTL without overflow on 360dp width',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapWithApp(const WelcomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('سلامتك تبدأ من هنا'), findsOneWidget);
      expect(find.text('ابدأ التسجيل'), findsOneWidget);
    },
  );

  testWidgets('OnboardingScreen shows unified 1/5 to 5/5 carousel', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithApp(const OnboardingScreen()));
    await tester.pumpAndSettle();

    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('أخبر طبيبك بأعراضك'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 5'), findsOneWidget);
  });
}
