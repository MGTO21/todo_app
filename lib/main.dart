import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'services/storage.dart';
import 'services/notifications.dart';
import 'pages/home_page.dart';
import 'pages/onboarding_page.dart';
import 'providers/settings_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.init();
  await Notifications.init();
  runApp(const ProviderScope(child: App()));
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4));
    // Providers are consumed via Consumer below; pre-reads removed.
    final baseText = GoogleFonts.cairoTextTheme(
      ThemeData(brightness: Brightness.light).textTheme,
    );
    final darkText = GoogleFonts.cairoTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    );
    return Consumer(
      builder: (context, ref, _) {
        final tm = ref.watch(themeModeProvider);
        final loc = ref.watch(localeProvider);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
          themeMode: tm,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: scheme,
            textTheme: baseText,
            appBarTheme: const AppBarTheme(centerTitle: true),
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: scheme.primary,
              brightness: Brightness.dark,
            ),
            textTheme: darkText,
            appBarTheme: const AppBarTheme(centerTitle: true),
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          locale: loc,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            const AppLocalizationsDelegate(),
          ],
          home: ref.watch(onboardingProvider)
              ? const HomePage()
              : const OnboardingPage(),
        );
      },
    );
  }
}
