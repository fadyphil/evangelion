import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';

extension JourneyMedalLabel on Medal {
  String label(AppLocalizations strings) => switch (this) {
    Medal.firstLight => strings.journeyMedalFirstLight,
    Medal.psalmist => strings.journeyMedalPsalmist,
    Medal.streakSeven => strings.journeyMedalStreakSeven,
    Medal.john => strings.journeyMedalJohn,
  };
}

const String _latinPercent = '%';

const String _arabicPercent = '٪';

String journeyPercent(AppLocalizations strings, double fraction) {
  final int percent = (fraction * 100).round();
  return '${strings.digits(percent)}'
      '${strings.isArabicArm ? _arabicPercent : _latinPercent}';
}
