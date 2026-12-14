import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';

extension ResultStringsPhrases on AppLocalizations {
  String messageFor({
    required bool isCorrect,
    required bool readingCompleted,
  }) => switch ((isCorrect, readingCompleted)) {
    (true, true) => resultCompleteMessage,
    (true, false) => resultPartialMessage,
    (false, _) => resultIncorrectMessage,
  };

  String streakLabelFor({required int current, required int longest}) {
    final String label = '$resultDay ${digits(current)}';
    if (current <= 0 || current < longest) return label;
    return '$label — $resultLongestYet';
  }
}
