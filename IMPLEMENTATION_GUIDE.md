# Multi-Language & Dark/Light Mode Implementation Guide

This guide explains how to use the multi-language (Arabic/English) and dark/light mode features throughout the app.

## Overview

The app now supports:
- **Multi-language**: Arabic and English with RTL support for Arabic
- **Theme modes**: Light, Dark, and System Default
- **Persistent settings**: Language and theme preferences are saved and restored

## Key Files

### Services
- `lib/services/language_service.dart` - Manages language state
- `lib/services/theme_service.dart` - Manages theme state

### Localization
- `lib/l10n/app_localizations.dart` - Translation strings for both languages

### Theme
- `lib/utils/theme_utils.dart` - Theme definitions (light/dark)

### Widgets
- `lib/widgets/language_theme_switcher.dart` - Quick toggle widgets

## How to Use in Your Screens

### 1. Access Localizations

```dart
import 'package:gaming_app/l10n/app_localizations.dart';

// In your widget
final localizations = AppLocalizations.of(context)!;

// Use translations
Text(localizations.home)
Text(localizations.signIn)
Text(localizations.myOrders)
```

### 2. Access Theme

```dart
final theme = Theme.of(context);
final isDark = theme.brightness == Brightness.dark;

// Use theme colors
Container(
  color: theme.scaffoldBackgroundColor,
  child: Text(
    'Hello',
    style: TextStyle(color: theme.textTheme.bodyLarge?.color),
  ),
)
```

### 3. Check Language Direction

```dart
final localizations = AppLocalizations.of(context)!;
final isArabic = localizations.locale.languageCode == 'ar';

// Use for RTL layout
Row(
  textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
  children: [...],
)
```

### 4. Access Language/Theme Services

```dart
import 'package:provider/provider.dart';
import 'package:gaming_app/services/language_service.dart';
import 'package:gaming_app/services/theme_service.dart';

// In your widget
final languageService = Provider.of<LanguageService>(context);
final themeService = Provider.of<ThemeService>(context);

// Change language
languageService.setLanguage(Locale('ar')); // or Locale('en')
languageService.toggleLanguage(); // Toggle between ar/en

// Change theme
themeService.setThemeMode(ThemeMode.dark); // or ThemeMode.light, ThemeMode.system
themeService.toggleTheme(); // Toggle between dark/light
```

## Common Patterns

### AppBar with Theme Support

```dart
AppBar(
  backgroundColor: theme.appBarTheme.backgroundColor,
  foregroundColor: theme.appBarTheme.foregroundColor,
  title: Text(localizations.home),
)
```

### Cards with Theme Support

```dart
Card(
  color: theme.cardColor,
  child: ListTile(
    title: Text(
      localizations.products,
      style: TextStyle(color: theme.textTheme.titleLarge?.color),
    ),
  ),
)
```

### Buttons with Theme Support

```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppTheme.primaryColor,
  ),
  onPressed: () {},
  child: Text(localizations.addToCart),
)
```

### Text Fields with Theme Support

```dart
TextFormField(
  decoration: InputDecoration(
    labelText: localizations.email,
    // Theme is automatically applied via InputDecorationTheme
  ),
)
```

## Adding New Translations

To add new translation keys:

1. Open `lib/l10n/app_localizations.dart`
2. Add the key-value pair to both `'en'` and `'ar'` maps:

```dart
'en': {
  // ... existing keys
  'my_new_key': 'My New Text',
},
'ar': {
  // ... existing keys
  'my_new_key': 'نصي الجديد',
},
```

3. Optionally add a getter for convenience:

```dart
String get myNewKey => translate('my_new_key');
```

4. Use it in your code:

```dart
Text(localizations.myNewKey)
// or
Text(localizations.translate('my_new_key'))
```

## RTL Support

For Arabic (RTL), Flutter automatically handles:
- Text alignment
- Icon positions
- ListTile layouts

For custom layouts, check direction:

```dart
final isArabic = localizations.locale.languageCode == 'ar';
Row(
  textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
  children: [
    Icon(isArabic ? Icons.arrow_back : Icons.arrow_forward),
    Text('Next'),
  ],
)
```

## Theme Colors

Use `AppTheme` constants for consistent colors:

```dart
import 'package:gaming_app/utils/theme_utils.dart';

// Primary colors (work in both themes)
AppTheme.primaryColor
AppTheme.primaryColorDark
AppTheme.secondaryColor

// Theme-aware colors
theme.scaffoldBackgroundColor
theme.cardColor
theme.textTheme.bodyLarge?.color
theme.iconTheme.color
```

## Quick Toggle Widgets

Use the pre-built widgets for quick access:

```dart
import 'package:gaming_app/widgets/language_theme_switcher.dart';

// Quick toggle buttons
LanguageThemeSwitcher()

// Full settings panel
LanguageThemeSettings()
```

## Example: Complete Screen

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/l10n/app_localizations.dart';
import 'package:gaming_app/services/language_service.dart';
import 'package:gaming_app/utils/theme_utils.dart';

class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        title: Text(localizations.home),
      ),
      body: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.welcome,
              style: theme.textTheme.headlineMedium,
            ),
            SizedBox(height: 16),
            Card(
              color: theme.cardColor,
              child: ListTile(
                title: Text(
                  localizations.products,
                  style: TextStyle(
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                trailing: Icon(
                  isArabic ? Icons.arrow_back : Icons.arrow_forward,
                  color: theme.iconTheme.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Checklist for Updating Screens

When updating a screen to support multi-language and themes:

- [ ] Import `AppLocalizations`
- [ ] Import `Theme.of(context)` or use `theme` variable
- [ ] Replace hardcoded strings with `localizations.xxx`
- [ ] Replace hardcoded colors with theme colors
- [ ] Use `theme.scaffoldBackgroundColor` for Scaffold background
- [ ] Use `theme.cardColor` for Card backgrounds
- [ ] Use `theme.textTheme` for text styles
- [ ] Use `theme.iconTheme.color` for icon colors
- [ ] Check RTL direction if needed for custom layouts
- [ ] Test in both languages (English/Arabic)
- [ ] Test in both themes (Light/Dark)

## Notes

- Language and theme preferences are automatically saved to SharedPreferences
- The app remembers user preferences across sessions
- RTL layout is automatically handled by Flutter for Arabic
- All Material widgets automatically adapt to the current theme
- Custom widgets should use theme colors for consistency
