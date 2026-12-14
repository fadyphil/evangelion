import 'package:evangelion/core/domain/entities/arabic_digits.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

extension EvaL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

extension AppLocalizationsArm on AppLocalizations {
  bool get isArabicArm => localeName.startsWith('ar');

  String digits(int value) => isArabicArm ? arabicIndicDigits(value) : '$value';
}
