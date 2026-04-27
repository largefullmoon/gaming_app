import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../services/theme_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/theme_utils.dart';

class LanguageThemeSwitcher extends StatelessWidget {
  const LanguageThemeSwitcher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final languageService = Provider.of<LanguageService>(context);
    final themeService = Provider.of<ThemeService>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isArabic = languageService.isArabic;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Language Toggle
        IconButton(
          icon: Icon(
            isArabic ? Icons.language : Icons.translate,
            color: theme.iconTheme.color,
          ),
          tooltip: localizations.language,
          onPressed: () {
            languageService.toggleLanguage();
          },
        ),
        // Theme Toggle
        IconButton(
          icon: Icon(
            isDark ? Icons.light_mode : Icons.dark_mode,
            color: theme.iconTheme.color,
          ),
          tooltip: isDark ? localizations.lightMode : localizations.darkMode,
          onPressed: () {
            themeService.toggleTheme();
          },
        ),
      ],
    );
  }
}

class LanguageThemeSettings extends StatelessWidget {
  const LanguageThemeSettings({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final languageService = Provider.of<LanguageService>(context);
    final themeService = Provider.of<ThemeService>(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Language Section
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            localizations.language,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListTile(
          leading: Icon(Icons.language, color: theme.iconTheme.color),
          title: Text(localizations.english),
          trailing: Radio<Locale>(
            value: const Locale('en'),
            groupValue: languageService.locale,
            onChanged: (Locale? value) {
              if (value != null) {
                languageService.setLanguage(value);
              }
            },
          ),
          onTap: () {
            languageService.setLanguage(const Locale('en'));
          },
        ),
        ListTile(
          leading: Icon(Icons.translate, color: theme.iconTheme.color),
          title: Text(localizations.arabic),
          trailing: Radio<Locale>(
            value: const Locale('ar'),
            groupValue: languageService.locale,
            onChanged: (Locale? value) {
              if (value != null) {
                languageService.setLanguage(value);
              }
            },
          ),
          onTap: () {
            languageService.setLanguage(const Locale('ar'));
          },
        ),
        
        Divider(height: 32),
        
        // Theme Section
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            localizations.theme,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListTile(
          leading: Icon(Icons.light_mode, color: theme.iconTheme.color),
          title: Text(localizations.lightMode),
          trailing: Radio<ThemeMode>(
            value: ThemeMode.light,
            groupValue: themeService.themeMode,
            onChanged: (ThemeMode? value) {
              if (value != null) {
                themeService.setThemeMode(value);
              }
            },
          ),
          onTap: () {
            themeService.setThemeMode(ThemeMode.light);
          },
        ),
        ListTile(
          leading: Icon(Icons.dark_mode, color: theme.iconTheme.color),
          title: Text(localizations.darkMode),
          trailing: Radio<ThemeMode>(
            value: ThemeMode.dark,
            groupValue: themeService.themeMode,
            onChanged: (ThemeMode? value) {
              if (value != null) {
                themeService.setThemeMode(value);
              }
            },
          ),
          onTap: () {
            themeService.setThemeMode(ThemeMode.dark);
          },
        ),
        ListTile(
          leading: Icon(Icons.brightness_auto, color: theme.iconTheme.color),
          title: Text(localizations.systemDefault),
          trailing: Radio<ThemeMode>(
            value: ThemeMode.system,
            groupValue: themeService.themeMode,
            onChanged: (ThemeMode? value) {
              if (value != null) {
                themeService.setThemeMode(value);
              }
            },
          ),
          onTap: () {
            themeService.setThemeMode(ThemeMode.system);
          },
        ),
      ],
    );
  }
}
