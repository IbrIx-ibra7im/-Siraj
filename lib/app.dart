import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/l10n/app_localizations.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/auth_screen.dart';
import 'package:my_app/presentation/screens/main_shell_screen.dart';
import 'package:my_app/presentation/screens/onboarding_language_screen.dart';

class UniMateApp extends ConsumerWidget {
  const UniMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final onboardingDone = ref.watch(onboardingCompleteProvider);
    final authDone = ref.watch(authCompletedProvider);

    Widget home;
    if (!onboardingDone) {
      home = const OnboardingLanguageScreen();
    } else if (!authDone) {
      home = const AuthScreen();
    } else {
      home = const MainShellScreen();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      theme: AppTheme.lightTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    );
  }
}
