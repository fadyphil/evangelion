abstract final class AppRoutes {
  static const String login = '/login';

  static const String home = '/';

  static const String reading = '/reading';

  static const String quiz = '/quiz';

  static const String settings = '/settings';

  static String get homeTab => home.substring(1);

  static const String communion = '/communion';

  static const String journey = '/journey';

  static String get communionTab => communion.substring(1);

  static String get journeyTab => journey.substring(1);

  static const String servant = '/servant';

  static const String servantReport = '/servant/report';

  static const String servantSchedule = '/servant/schedule';

  static const String servantQuestions = '/servant/questions';

  static const String fallback = '*';
}

const String quizLanguageQuery = 'lang';
