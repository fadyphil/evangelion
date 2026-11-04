import 'dart:async';

import 'package:evangelion/l10n/app_localizations_ar.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  String get authEmailLabel;

  String get authEmailHint;

  String get authPasswordLabel;

  String get authPasswordHint;

  String get authEnterTheWord;

  String get authEmailInvalid;

  String get authPasswordTooShort;

  String get authUnavailableSuffix;

  String get authRoleLabel;

  String get authRoleKid;

  String get authRoleServant;

  String get authRoleAdmin;

  String get homeGreetingMorning;

  String get homeGreetingAfternoon;

  String get homeGreetingEvening;

  String get homeGreetingSeparator;

  String get homeStreakLabel;

  String get homeUnavailableSuffix;

  String get homeGreetingVigil;

  String get homePeace;

  String get homeDays;

  String get homeVerseOfTheDay;

  String get homeLastLight;

  String get homeNoLightRef;

  String get homeNoLight;

  String get homeResumeHint;

  String get homeSelah;

  String get homeSecondsOfSilence;

  String get homeSelahBegin;

  String get homeSelahEnd;

  String get homeSelahAmen;

  String get homeTheLibrary;

  String get homeScrolls;

  String get homeOpenBooks;

  String get homeVerses;

  String get homeSealed;

  String get homeCategoryPoetry;

  String get homeCategoryGospel;

  String get homeCategoryTorah;

  String get homeCategoryProphets;

  String get homeCategoryHistory;

  String get homeCategoryApocalypse;

  String get homeStreakLoading;

  String get homeVerseLoading;

  String get homeLastLightLoading;

  String get homeLibraryLoading;

  String get homeLibraryEmptyTitle;

  String get homeLibraryEmptyMessage;

  String get leaderboardTitle;

  String get leaderboardWindowWeekly;

  String get leaderboardWindowMonthly;

  String get leaderboardWindowAllTime;

  String get leaderboardEmptyTitle;

  String get leaderboardEmptyBody;

  String get leaderboardUnranked;

  String leaderboardRowSemantics(
    int count,
    String digits,
    int streakCount,
    String streakDigits,
    String initials,
    String rank,
    String isReader,
  );

  String get leaderboardMetricLight;

  String get leaderboardMetricStreaks;

  String leaderboardWitness(String position);

  String get leaderboardYou;

  String leaderboardGapLine(String name, String n);

  String leaderboardPassHint(String n);

  String get leaderboardNoReset;

  String leaderboardResetsIn(
    String days,
    String hours,
    String dayUnit,
    String hourUnit,
  );

  String leaderboardCheerSent(String name);

  String get leaderboardVeil;

  String get leaderboardRetry;

  String get leaderboardScopeLabel;

  String get leaderboardMetricLabel;

  String get leaderboardDayUnit;

  String get leaderboardHourUnit;

  String get homeRetry;

  String get quizExit;

  String get quizProgress;

  String get quizRefraction;

  String get quizCheckAnswer;

  String get quizNextQuestion;

  String get quizSeeResults;

  String get quizCorrectSuffix;

  String get quizIncorrectSuffix;

  String get quizAlreadyAnsweredSuffix;

  String get quizUnavailableSuffix;

  String get quizRetry;

  String get quizNoQuestionsTitle;

  String get quizNoQuestionsMessage;

  String get readingBack;

  String get readingTextSize;

  String get readingFontSize;

  String get readingDecreaseFontSize;

  String get readingIncreaseFontSize;

  String get readingBookmark;

  String get readingUnavailableSuffix;

  String get readingPassage;

  String get readingVerse;

  String get readingRetry;

  String get readingLoading;

  String get readingEmptyTitle;

  String get readingEmptyMessage;

  String get quizLoading;

  String get leaderboardLoading;

  String get journeyLoading;

  String get journeyMedalsEmptyTitle;

  String get journeyMedalsEmptyMessage;

  String get servantReportLoading;

  String get resultReflectAgain;

  String get resultBackHome;

  String get resultThisAnswer;

  String get resultBestRun;

  String get resultDay;

  String get resultLongestYet;

  String get resultCompleteMessage;

  String get resultPartialMessage;

  String get resultIncorrectMessage;

  String resultTotalCaption(int count);

  String get settingsTitle;

  String get settingsBack;

  String get settingsLanguageLabel;

  String get settingsWsLang;

  String get settingsThemeGroup;

  String get settingsDaylight;

  String get settingsWsLight;

  String get settingsShaderEngine;

  String get settingsCurtainShape;

  String get settingsCurtainTop;

  String get settingsCurtainBottom;

  String get settingsCurtainSides;

  String get settingsCurtainShafts;

  String get settingsReach;

  String get settingsBrightness;

  String get settingsTouchGlow;

  String get settingsHue;

  String get settingsMultichromeMelt;

  String get settingsRayCombing;

  String get settingsWhiteCores;

  String get settingsDotVeil;

  String get settingsRitualGroup;

  String get settingsFocusDelay;

  String get settingsSelahLength;

  String get settingsBreathGuide;

  String get settingsVespersAutoDim;

  String get settingsReduceMotion;

  String get settingsCalmMotion;

  String get settingsHaptics;

  String get settingsCommunionGroup;

  String get settingsVeilWitnesses;

  String get settingsShowPodium;

  String get settingsTypeSize;

  String get settingsFontScale;

  String get settingsDecreaseFontSize;

  String get settingsIncreaseFontSize;

  String get settingsRestoreDefaults;

  String get settingsRestored;

  String get settingsAbout;

  String get settingsShaders;

  String get settingsTokens;

  String get settingsVersion;

  String get settingsLanguageEnglish;

  String get settingsLanguageArabic;

  String get settingsPreferencesUnavailable;

  String get settingsRetry;

  String get dockHome;

  String get dockRead;

  String get dockToday;

  String get dockBoard;

  String get dockJourney;

  String get readingVerses;

  String get readingQuiz;

  String get readingQuestions;

  String get readingListen;

  String get readingBookmarkOn;

  String get readingBookmarkOff;

  String get journeyTitle;

  String get journeyScribe;

  String get journeyStreakSub;

  String get journeyRingVerses;

  String get journeyRingQuizzes;

  String get journeyRingAccuracy;

  String get journeyMedals;

  String get journeyMedalFirstLight;

  String get journeyMedalPsalmist;

  String get journeyMedalStreakSeven;

  String get journeyMedalJohn;

  String get journeyAccount;

  String get journeyRowBoard;

  String get journeyRowSettings;

  String get journeyRowShare;

  String get journeyRowPlans;

  String get journeyUnavailableSuffix;

  String get journeyRetry;

  String get servantHubTitle;

  String get servantHubReportTitle;

  String get servantHubScheduleTitle;

  String get servantHubQuestionsTitle;

  String get servantHubReaderTitle;

  String get servantReportTitle;

  String get servantReportGroupLabel;

  String get servantReportDateLabel;

  String get servantReportSubmit;

  String get servantReportTotalStudents;

  String get servantReportCompleted;

  String get servantReportEmptyTitle;

  String get servantReportEmptyMessage;

  String get servantReportRetry;

  String get servantReportPoints;

  String get servantReportStreak;

  String get servantReportProgress;

  String get servantReportInvalidGroup;

  String get servantReportMissingDate;

  String get servantReportInvalidDate;

  String get servantScheduleTitle;

  String get servantScheduleGroupIdsLabel;

  String get servantScheduleGroupIdsHint;

  String get servantScheduleDateLabel;

  String get servantScheduleDateHint;

  String get servantScheduleBookLabel;

  String get servantScheduleStartChapterLabel;

  String get servantScheduleStartVerseLabel;

  String get servantScheduleEndChapterLabel;

  String get servantScheduleEndVerseLabel;

  String get servantScheduleExcludedLabel;

  String get servantScheduleExcludedHint;

  String get servantScheduleAiLabel;

  String get servantScheduleAiWarning;

  String get servantScheduleUpsertWarning;

  String get servantScheduleSubmit;

  String get servantScheduleRetry;

  String get servantScheduleErrorEmptyGroupIds;

  String get servantScheduleErrorInvalidNumber;

  String get servantScheduleErrorInvalidDate;

  String get servantScheduleErrorInvalidExcludedVerse;

  String get servantScheduleErrorReversedRange;

  String get servantQuestionsTitle;

  String get servantQuestionsReadingIdLabel;

  String get servantQuestionsReadingIdNote;

  String get servantQuestionsTypeLabel;

  String get servantQuestionsTypeMcq;

  String get servantQuestionsTypeTrueFalse;

  String get servantQuestionsTypeShortAnswer;

  String get servantQuestionsPromptArLabel;

  String get servantQuestionsPromptEnLabel;

  String get servantQuestionsOptionArLabel;

  String get servantQuestionsOptionEnLabel;

  String get servantQuestionsCorrectAnswerLabel;

  String get servantQuestionsPointsLabel;

  String get servantQuestionsOrderLabel;

  String get servantQuestionsDraftButton;

  String get servantQuestionsCommitButton;

  String get servantQuestionsNextButton;

  String get servantQuestionsAddOption;

  String get servantQuestionsRemoveOption;

  String get servantQuestionsRetry;

  String get servantQuestionsErrorMissingReadingId;

  String get servantQuestionsErrorEmptyPrompt;

  String get servantQuestionsErrorEmptyCorrectAnswer;

  String get servantQuestionsErrorInvalidCorrectAnswer;

  String get servantQuestionsEmptyOptions;

  String get servantQuestionsErrorInvalidNumber;

  String get servantQuestionsErrorDraftForAnotherReading;

  String get servantHubRoleAdmin;

  String get servantHubRoleViewer;

  String get servantHubRoleReader;

  String get servantHubReportBlurb;

  String get servantHubScheduleBlurb;

  String get servantHubQuestionsBlurb;

  String get servantHubReaderBlurb;

  String get servantHubDutiesLabel;

  String get servantCohortAndDayLabel;

  String get servantPassageLabel;

  String get servantQuestionLabel;

  String get servantTheReadingLabel;

  String get servantAnswerLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
