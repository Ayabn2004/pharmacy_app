import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';
import '../l10n/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final lang = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.settings),
      ),

      body: settingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),

        data: (settings) {
          return ListView(
            children: [
              // Language settings
              ListTile(
                title: Text(lang.language),
                subtitle: Text(lang.chooseLanguage),
              ),

              // Language selection
              RadioGroup<String>(
                groupValue: settings.languageCode,
                onChanged: (value) {
                  if (value != null) {
                    ref
                        .read(settingsProvider.notifier)
                        .setLanguage(value);
                  }
                },
                child: Column(
                  children: [
                    // English
                    RadioListTile<String>(
                      title: Text(lang.english),
                      value: 'en',
                    ),

                    // French
                    RadioListTile<String>(
                      title: Text(lang.french),
                      value: 'fr',
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Dark mode
              SwitchListTile(
                title: Text(lang.darkMode),
                subtitle: Text(lang.enableDarkTheme),
                value: settings.isDarkMode,
                onChanged: (value) {
                  ref
                      .read(settingsProvider.notifier)
                      .setDarkMode(value);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}