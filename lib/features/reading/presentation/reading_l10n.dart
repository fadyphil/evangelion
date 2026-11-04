import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';

extension ReadingStringsPhrases on AppLocalizations {
  String quizCaption(int count) =>
      '$readingQuiz · ${digits(count)} $readingQuestions';

  String crumbMeta({required String category, required int verses}) =>
      '$category · ${digits(verses)} $readingVerses';

  String listeningUnavailable(String suffix) => '$readingListen — $suffix';
}
