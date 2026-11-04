import 'package:evangelion/l10n/app_localizations.dart';

extension QuizStringsPhrases on AppLocalizations {
  String quizCrumb(String reference) => '$quizRefraction · $reference';

  String optionLabel({
    required String letter,
    required String text,
    String? suffix,
  }) => suffix == null || suffix.isEmpty
      ? '$letter. $text'
      : '$letter. $text — $suffix';
}
