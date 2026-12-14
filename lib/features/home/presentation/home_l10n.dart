import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/home/domain/greeting_period.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

extension HomeStringsPhrases on AppLocalizations {
  String greetingWord(GreetingPeriod period) => switch (period) {
    GreetingPeriod.morning => homeGreetingMorning,
    GreetingPeriod.afternoon => homeGreetingAfternoon,
    GreetingPeriod.evening => homeGreetingEvening,
    GreetingPeriod.vigil => homeGreetingVigil,
  };

  String get retryLabelFamily =>
      isArabicArm ? EvaTypography.arabicFamily : EvaTypography.uiFamily;

  String peaceWith(String? name) => name == null
      ? homePeace
      : '$homePeace$homeGreetingSeparator${firstNameOf(name)}';

  String selahSeconds(int seconds) =>
      '${digits(seconds)} $homeSecondsOfSilence';

  String scrollsOpen({required int scrolls, required int open}) =>
      '${digits(scrolls)} $homeScrolls · ${digits(open)} $homeOpenBooks';

  String verseCount(int count) => '${digits(count)} $homeVerses';
}

String firstNameOf(String displayName) {
  final String trimmed = displayName.trim();
  final int space = trimmed.indexOf(' ');
  return space <= 0 ? trimmed : trimmed.substring(0, space);
}

extension LibraryCategoryLabel on LibraryCategory {
  String label(AppLocalizations strings) => switch (this) {
    LibraryCategory.poetry => strings.homeCategoryPoetry,
    LibraryCategory.gospel => strings.homeCategoryGospel,
    LibraryCategory.torah => strings.homeCategoryTorah,
    LibraryCategory.prophets => strings.homeCategoryProphets,
    LibraryCategory.history => strings.homeCategoryHistory,
    LibraryCategory.apocalypse => strings.homeCategoryApocalypse,
  };
}

extension LibraryBookArm on LibraryBook {
  String nameFor(TextDirection direction) =>
      direction == TextDirection.rtl ? nameAr : nameEn;
}
