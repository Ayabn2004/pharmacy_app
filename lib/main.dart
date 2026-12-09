import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/login_page.dart';
import 'providers/settings_provider.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(
    const ProviderScope(
      child: PharmacyApp(),
    ),
  );
}

class PharmacyApp extends ConsumerWidget {
  const PharmacyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return settingsAsync.when(
      loading: () => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),

      error: (error, stack) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Settings error: $error'),
          ),
        ),
      ),

      data: (settings) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Pharmacy',

          locale: Locale(settings.languageCode),

          supportedLocales:
          AppLocalizations.supportedLocales,

          localizationsDelegates:
          AppLocalizations.localizationsDelegates,

          theme: ThemeData(
            primarySwatch: Colors.green,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),

          darkTheme: ThemeData(
            primarySwatch: Colors.green,
            brightness: Brightness.dark,
          ),

          themeMode: settings.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,

          home: const LoginPage(),
        );
      },
    );
  }
}
