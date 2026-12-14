import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

extension SettingsLanguageName on AppLocalizations {
  String languageLabelFor(ReadingLanguage language) => switch (language) {
    ReadingLanguage.english => settingsLanguageEnglish,
    ReadingLanguage.arabic => settingsLanguageArabic,
  };
}

ReadingLanguage selectedLanguageOf(BuildContext context) =>
    ReadingLanguage.forLocale(Localizations.localeOf(context).languageCode);
