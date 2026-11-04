import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/quiz_session.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/features/auth/domain/login_credentials.dart';
import 'package:evangelion/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:evangelion/features/home/domain/greeting_period.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/journey/domain/journey_rings.dart';
import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';
import 'package:evangelion/features/journey/presentation/bloc/journey_cubit.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/load_leaderboard.dart';
import 'package:evangelion/features/leaderboard/presentation/bloc/leaderboard_cubit.dart';
import 'package:evangelion/features/quiz/domain/refreshed_questions.dart';
import 'package:evangelion/features/quiz/domain/usecases/submit_answer.dart';
import 'package:evangelion/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:evangelion/features/reading/presentation/bloc/reading_cubit.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';
import 'package:evangelion/features/servant/domain/entities/roster_student.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:evangelion/features/servant/domain/usecases/commit_questions.dart';
import 'package:evangelion/features/servant/domain/usecases/generate_ai_draft.dart';
import 'package:evangelion/features/servant/domain/usecases/load_daily_report.dart';
import 'package:evangelion/features/servant/presentation/cubit/question_authoring_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/schedule_reading_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/servant_report_cubit.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/freezed_types.dart';

void main() {
  group('entities', () {
    test('`Verse`', () {
      _equalAndDistinct('Verse', _verse(), _verse());
      _differsInEveryField(
        'Verse',
        _verse(),
        fields: 5,
        variants: <({String field, Verse value})>[
          (field: 'bookNumber', value: _verse(bookNumber: 44)),
          (field: 'chapter', value: _verse(chapter: 4)),
          (field: 'number', value: _verse(number: 2)),
          (field: 'text', value: _verse(text: 'other')),
          (field: 'textClean', value: _verse(textClean: 'clean')),
        ],
      );
    });

    test('`ScriptureText`', () {
      _equalAndDistinct('ScriptureText', _passage(), _passage());
      _differsInEveryField(
        'ScriptureText',
        _passage(),
        fields: 11,
        variants: <({String field, ScriptureText value})>[
          (field: 'readingId', value: _passage(readingId: 'other')),
          (field: 'groupId', value: _passage(groupId: 4)),
          (
            field: 'scheduledDate',
            value: _passage(scheduledDate: '2026-10-05'),
          ),
          (
            field: 'language',
            value: _passage(language: ReadingLanguage.arabic),
          ),
          (field: 'reference', value: _passage(reference: 'John 3:1-6')),
          (field: 'translation', value: _passage(translation: 'NKJV')),
          (field: 'verses', value: _passage(verses: const <Verse>[])),
          (field: 'questions', value: _passage(questions: <Question>[])),
          (field: 'isFullyCompleted', value: _passage(isFullyCompleted: false)),
          (field: 'pointsEarnedToday', value: _passage(pointsEarnedToday: 0)),
          (field: 'currentStreak', value: _passage(currentStreak: 0)),
        ],
      );
    });

    test('`TodayReading`', () {
      _equalAndDistinct('TodayReading', _today(), _today());
      _differsInEveryField(
        'TodayReading',
        _today(),
        fields: 13,
        variants: <({String field, TodayReading value})>[
          (field: 'readingId', value: _today(readingId: 'other')),
          (field: 'groupId', value: _today(groupId: 4)),
          (field: 'scheduledDate', value: _today(scheduledDate: '2026-10-05')),
          (field: 'language', value: _today(language: ReadingLanguage.arabic)),
          (field: 'reference', value: _today(reference: 'John 3:1-6')),
          (field: 'translation', value: _today(translation: 'NKJV')),
          (field: 'verseCount', value: _today(verseCount: 4)),
          (field: 'firstVerseText', value: _today(firstVerseText: 'other')),
          (field: 'questionCount', value: _today(questionCount: 0)),
          (
            field: 'answeredQuestionCount',
            value: _today(answeredQuestionCount: 0),
          ),
          (field: 'isFullyCompleted', value: _today(isFullyCompleted: false)),
          (field: 'pointsEarnedToday', value: _today(pointsEarnedToday: 0)),
          (field: 'currentStreak', value: _today(currentStreak: 0)),
        ],
      );
    });

    test('`Question`', () {
      _equalAndDistinct('Question', _question(), _question());
      _differsInEveryField(
        'Question',
        _question(),
        fields: 9,
        variants: <({String field, Question value})>[
          (field: 'id', value: _question(id: 'question-2')),
          (field: 'sortOrder', value: _question(sortOrder: 2)),
          (field: 'type', value: _question(type: 'bool')),
          (field: 'prompt', value: _question(prompt: 'other')),
          (
            field: 'options',
            value: _question(options: const <String, String>{}),
          ),
          (field: 'pointsValue', value: _question(pointsValue: 20)),
          (field: 'alreadyAnswered', value: _question(alreadyAnswered: true)),
          (field: 'userAnswer', value: _question(userAnswer: 'A')),
          (field: 'isCorrect', value: _question(isCorrect: true)),
        ],
      );
    });

    test('`LeaderboardRow`', () {
      _equalAndDistinct('LeaderboardRow', _row(), _row());
      _differsInEveryField(
        'LeaderboardRow',
        _row(),
        fields: 6,
        variants: <({String field, LeaderboardRow value})>[
          (field: 'rank', value: _row(rank: 2)),
          (field: 'score', value: _row(score: 120)),
          (field: 'initials', value: _row(initials: 'DM')),
          (field: 'userId', value: _row(userId: 'someone-else')),
          (field: 'fullName', value: _row(fullName: 'David Mina (Grade 5)')),
          (field: 'currentStreak', value: _row(currentStreak: 21)),
        ],
      );
    });

    test('`LeaderboardStanding`', () {
      _equalAndDistinct('LeaderboardStanding', _standing(), _standing());
      _differsInEveryField(
        'LeaderboardStanding',
        _standing(),
        fields: 2,
        variants: <({String field, LeaderboardStanding value})>[
          (field: 'rank', value: _standing(rank: 4)),
          (field: 'score', value: _standing(score: 90)),
        ],
      );
    });

    test(
      '`LeaderboardStanding`, and a null `rank` is a value not an absence',
      () {
        const LeaderboardStanding unranked = LeaderboardStanding(
          rank: null,
          score: 0,
        );
        expect(unranked, isNot(const LeaderboardStanding(rank: 0, score: 0)));
        expect(unranked, const LeaderboardStanding(rank: null, score: 0));
      },
    );

    test('`LeaderboardBoard`, and its `rows` compares by CONTENT', () {
      _equalAndDistinct('LeaderboardBoard', _board(), _board());
      expect(_board(), _board());
      expect(
        _board(rows: <LeaderboardRow>[_row(), _row(rank: 2)]),
        isNot(_board(rows: <LeaderboardRow>[_row()])),
        reason: 'two rows and one row are different boards',
      );
      _differsInEveryField(
        'LeaderboardBoard',
        _board(),
        fields: 5,
        variants: <({String field, LeaderboardBoard value})>[
          (field: 'window', value: _board(window: LeaderboardWindow.monthly)),
          (field: 'groupId', value: _board(groupId: 4)),
          (
            field: 'rows',
            value: _board(rows: <LeaderboardRow>[_row(), _row(rank: 2)]),
          ),
          (
            field: 'standing',
            value: _board(standing: _standing(rank: 1, score: 80)),
          ),

          (field: 'cohortSize', value: _board(cohortSize: null)),
        ],
      );
    });

    test('`LeaderboardQuery`, the params object, with no nullable field', () {
      _equalAndDistinct('LeaderboardQuery', _query(), _query());
      _differsInEveryField(
        'LeaderboardQuery',
        _query(),
        fields: 2,
        variants: <({String field, LeaderboardQuery value})>[
          (field: 'window', value: _query(window: LeaderboardWindow.allTime)),
          (field: 'limit', value: _query(limit: 50)),
        ],
      );
    });

    test('`LeaderboardState`, and `failure`/`board` are independent', () {
      _equalAndDistinct(
        'LeaderboardState',
        _leaderboardState(),
        _leaderboardState(),
      );
      _differsInEveryField(
        'LeaderboardState',
        _leaderboardState(),
        fields: 7,
        variants: <({String field, LeaderboardState value})>[
          (
            field: 'status',
            value: _leaderboardState(status: LeaderboardStatus.failed),
          ),
          (
            field: 'window',
            value: _leaderboardState(window: LeaderboardWindow.allTime),
          ),
          (
            field: 'board',
            value: _leaderboardState(board: _board(rows: <LeaderboardRow>[])),
          ),
          (
            field: 'failure',
            value: _leaderboardState(
              status: LeaderboardStatus.failed,
              failure: const Failure(
                kind: FailureKind.network,
                message: 'Could not reach the server.',
              ),
            ),
          ),
          (
            field: 'metric',
            value: _leaderboardState(metric: LeaderboardMetric.streaks),
          ),
          (
            field: 'cheered',
            value: _leaderboardState(cheered: const <String>{'peter'}),
          ),
          (field: 'readerName', value: _leaderboardState(readerName: 'David')),
        ],
      );
    });

    test('`StreakSummary`', () {
      _equalAndDistinct('StreakSummary', _streak(), _streak());
      _differsInEveryField(
        'StreakSummary',
        _streak(),
        fields: 8,
        variants: <({String field, StreakSummary value})>[
          (field: 'currentStreak', value: _streak(currentStreak: 4)),
          (field: 'longestStreak', value: _streak(longestStreak: 7)),
          (
            field: 'lastCompletedDate',
            value: _streak(lastCompletedDate: '2026-10-02'),
          ),
          (
            field: 'todayStatus',
            value: _streak(todayStatus: StreakTodayStatus.completed),
          ),
          (field: 'todayCompleted', value: _streak(todayCompleted: true)),
          (field: 'todayScheduled', value: _streak(todayScheduled: false)),
          (field: 'nextMilestone', value: _streak(nextMilestone: 5)),
          (field: 'daysToMilestone', value: _streak(daysToMilestone: 0)),
        ],
      );
    });

    test('`SubmitResult`', () {
      _equalAndDistinct('SubmitResult', _submit(), _submit());
      _differsInEveryField(
        'SubmitResult',
        _submit(),
        fields: 7,
        variants: <({String field, SubmitResult value})>[
          (field: 'questionId', value: _submit(questionId: 'question-2')),
          (field: 'isCorrect', value: _submit(isCorrect: false)),
          (field: 'pointsEarned', value: _submit(pointsEarned: 0)),
          (field: 'currentTotalPoints', value: _submit(currentTotalPoints: 0)),
          (field: 'currentStreak', value: _submit(currentStreak: 4)),
          (field: 'longestStreak', value: _submit(longestStreak: 7)),
          (field: 'readingCompleted', value: _submit(readingCompleted: false)),
        ],
      );
    });

    test('`StreakHistoryEntry`', () {
      _equalAndDistinct('StreakHistoryEntry', _historyRow(), _historyRow());
      _differsInEveryField(
        'StreakHistoryEntry',
        _historyRow(),
        fields: 12,
        variants: <({String field, StreakHistoryEntry value})>[
          (field: 'readingId', value: _historyRow(readingId: _otherUserId())),
          (
            field: 'scheduledDate',
            value: _historyRow(scheduledDate: '2026-10-04'),
          ),
          (field: 'bookNumber', value: _historyRow(bookNumber: 19)),
          (field: 'bookNameEn', value: _historyRow(bookNameEn: 'Psalms')),
          (field: 'bookNameAr', value: _historyRow(bookNameAr: 'المزامير')),
          (field: 'referenceEn', value: _historyRow(referenceEn: 'Ps 23:1')),
          (
            field: 'referenceAr',
            value: _historyRow(referenceAr: 'المزامير 23: 1'),
          ),
          (field: 'totalQuestions', value: _historyRow(totalQuestions: 6)),
          (
            field: 'answeredQuestions',
            value: _historyRow(answeredQuestions: 2),
          ),
          (field: 'correctAnswers', value: _historyRow(correctAnswers: 1)),
          (field: 'pointsEarned', value: _historyRow(pointsEarned: 10)),
          (field: 'isCompleted', value: _historyRow(isCompleted: true)),
        ],
      );
    });

    test('`LibraryBook`', () {
      _equalAndDistinct('LibraryBook', _libraryBook(), _libraryBook());
      _differsInEveryField(
        'LibraryBook',
        _libraryBook(),
        fields: 7,
        variants: <({String field, LibraryBook value})>[
          (field: 'id', value: _libraryBook(id: 'john')),
          (field: 'nameEn', value: _libraryBook(nameEn: 'john')),
          (field: 'nameAr', value: _libraryBook(nameAr: 'يوحنا')),
          (
            field: 'category',
            value: _libraryBook(category: LibraryCategory.gospel),
          ),
          (field: 'sealed', value: _libraryBook(sealed: true)),
          (field: 'bloomArgb', value: _libraryBook(bloomArgb: 0x80F4E3B2)),
          (field: 'verseCount', value: _libraryBook(verseCount: null)),
        ],

        note:
            'the nullable `verseCount` is varied to null, which is the sealed '
            'books\' real state (`redesign.html:1032-1035` holds no verse array)',
      );
    });

    test('`AuthSession`', () {
      _equalAndDistinct('AuthSession', _session(), _session());
      _differsInEveryField(
        'AuthSession',
        _session(),
        fields: 6,
        variants: <({String field, AuthSession value})>[
          (field: 'userId', value: _session(userId: _otherUserId())),
          (field: 'email', value: _session(email: 'other@example.com')),
          (field: 'displayName', value: _session(displayName: 'Someone')),
          (field: 'initials', value: _session(initials: 'XX')),
          (field: 'role', value: _session(role: UserRole.adminServant)),

          (field: 'createdAt', value: _session(createdAt: _laterInstant())),
        ],
      );
    });

    test('`QuizAnswer`', () {
      _equalAndDistinct('QuizAnswer', _answer(), _answer());
      _differsInEveryField(
        'QuizAnswer',
        _answer(),
        fields: 3,
        variants: <({String field, QuizAnswer value})>[
          (field: 'question', value: _answer(question: _question(id: 'other'))),
          (field: 'selectedLetter', value: _answer(selectedLetter: 'B')),
          (field: 'verdict', value: _answer(verdict: _submit())),
        ],
      );
    });

    test('`QuizSession`', () {
      _equalAndDistinct('QuizSession', _session_(), _session_());
      _differsInEveryField(
        'QuizSession',
        _session_(),
        fields: 2,
        variants: <({String field, QuizSession value})>[
          (field: 'readingId', value: _session_(readingId: 'other')),
          (field: 'answers', value: _session_(answers: const <QuizAnswer>[])),
        ],
      );
    });

    test('`JourneyState`', () {
      _equalAndDistinct('JourneyState', _journeyState(), _journeyState());
      _differsInEveryField(
        'JourneyState',
        _journeyState(),
        fields: 8,
        variants: <({String field, JourneyState value})>[
          (
            field: 'status',
            value: _journeyState(
              status: JourneyStatus.failed,
              session: _session(),
              summary: _streak(),
              rings: _rings(),
              shelf: _shelf(),
              failure: _failure(),
            ),
          ),
          (
            field: 'session',
            value: _journeyState(
              session: _session(displayName: 'Another Reader'),
              summary: _streak(),
              rings: _rings(),
              shelf: _shelf(),
              failure: _failure(),
            ),
          ),
          (
            field: 'summary',
            value: _journeyState(
              session: _session(),
              summary: _streak(currentStreak: 9),
              rings: _rings(),
              shelf: _shelf(),
              failure: _failure(),
            ),
          ),
          (
            field: 'rings',
            value: _journeyState(
              session: _session(),
              summary: _streak(),
              rings: _rings(completion: 0.5),
              shelf: _shelf(),
              failure: _failure(),
            ),
          ),
          (
            field: 'constellations',
            value: _journeyState(
              session: _session(),
              summary: _streak(),
              rings: _rings(),
              constellations: 3,
              shelf: _shelf(),
              failure: _failure(),
            ),
          ),
          (
            field: 'starsLit',
            value: _journeyState(
              session: _session(),
              summary: _streak(),
              rings: _rings(),
              starsLit: 11,
              shelf: _shelf(),
              failure: _failure(),
            ),
          ),
          (
            field: 'shelf',
            value: _journeyState(
              session: _session(),
              summary: _streak(),
              rings: _rings(),
              shelf: _shelf(total: 24),
              failure: _failure(),
            ),
          ),
          (
            field: 'failure',
            value: _journeyState(
              session: _session(),
              summary: _streak(),
              rings: _rings(),
              shelf: _shelf(),
              failure: Failure(
                kind: FailureKind.network,
                message: _text('boom'),
                statusCode: _int(500),
              ),
            ),
          ),
        ],
      );
    });

    test('`RefreshedQuestions`', () {
      _equalAndDistinct('RefreshedQuestions', _refreshed(), _refreshed());
      _differsInEveryField(
        'RefreshedQuestions',
        _refreshed(),
        fields: 2,
        variants: <({String field, RefreshedQuestions value})>[
          (field: 'readingId', value: _refreshed(readingId: 'other')),
          (field: 'questions', value: _refreshed(questions: <Question>[])),
        ],
      );
    });

    test('`SubmitAnswerParams`', () {
      _equalAndDistinct('SubmitAnswerParams', _params(), _params());
      _differsInEveryField(
        'SubmitAnswerParams',
        _params(),
        fields: 3,
        variants: <({String field, SubmitAnswerParams value})>[
          (field: 'readingId', value: _params(readingId: 'other')),
          (field: 'questionId', value: _params(questionId: 'question-2')),
          (field: 'answer', value: _params(answer: 'B')),
        ],
      );
    });
  });

  group('the servant portal', () {
    test('`ExcludedVerse`', () {
      _equalAndDistinct('ExcludedVerse', _excludedVerse(), _excludedVerse());
      _differsInEveryField(
        'ExcludedVerse',
        _excludedVerse(),
        fields: 2,
        variants: <({String field, ExcludedVerse value})>[
          (field: 'chapter', value: _excludedVerse(chapter: 4)),
          (field: 'verse', value: _excludedVerse(verse: 7)),
        ],
      );
    });

    test('`ReadingSchedule`', () {
      _equalAndDistinct('ReadingSchedule', _schedule(), _schedule());
      _differsInEveryField(
        'ReadingSchedule',
        _schedule(),
        fields: 9,
        variants: <({String field, ReadingSchedule value})>[
          (field: 'groupIds', value: _schedule(groupIds: <int>[4])),
          (
            field: 'scheduledDate',
            value: _schedule(scheduledDate: '2026-10-22'),
          ),
          (field: 'bookNumber', value: _schedule(bookNumber: 44)),
          (field: 'startChapter', value: _schedule(startChapter: 2)),
          (field: 'startVerse', value: _schedule(startVerse: 3)),

          (field: 'endChapter', value: _schedule(endChapter: null)),
          (field: 'endVerse', value: _schedule(endVerse: 6)),
          (
            field: 'excludedVerses',
            value: _schedule(excludedVerses: <ExcludedVerse>[]),
          ),
          (
            field: 'generateAiQuestions',
            value: _schedule(generateAiQuestions: true),
          ),
        ],
      );
    });

    test('`ScheduleResult`', () {
      _equalAndDistinct('ScheduleResult', _scheduleResult(), _scheduleResult());
      _differsInEveryField(
        'ScheduleResult',
        _scheduleResult(),
        fields: 2,
        variants: <({String field, ScheduleResult value})>[
          (field: 'message', value: _scheduleResult(message: 'other')),
          (field: 'readingIds', value: _scheduleResult(readingIds: <String>[])),
        ],
      );
    });

    test('`QuestionOption`', () {
      _equalAndDistinct('QuestionOption', _option(), _option());
      _differsInEveryField(
        'QuestionOption',
        _option(),
        fields: 2,
        variants: <({String field, QuestionOption value})>[
          (field: 'ar', value: _option(ar: 'آخر')),
          (field: 'en', value: _option(en: 'Another')),
        ],
      );
    });

    test('`QuestionDraft`', () {
      _equalAndDistinct('QuestionDraft', _questionDraft(), _questionDraft());
      _differsInEveryField(
        'QuestionDraft',
        _questionDraft(),
        fields: 8,
        variants: <({String field, QuestionDraft value})>[
          (field: 'type', value: _questionDraft(type: QuestionType.trueFalse)),
          (field: 'promptAr', value: _questionDraft(promptAr: 'سؤال آخر')),
          (
            field: 'promptEn',
            value: _questionDraft(promptEn: 'Another question'),
          ),
          (
            field: 'options',
            value: _questionDraft(options: <String, QuestionOption>{}),
          ),
          (field: 'correctAnswer', value: _questionDraft(correctAnswer: 'B')),
          (field: 'pointsValue', value: _questionDraft(pointsValue: 20)),
          (field: 'sortOrder', value: _questionDraft(sortOrder: 2)),
          (field: 'isApproved', value: _questionDraft(isApproved: false)),
        ],
      );
    });

    test('`CommitResult`', () {
      _equalAndDistinct('CommitResult', _commitResult(), _commitResult());
      _differsInEveryField(
        'CommitResult',
        _commitResult(),
        fields: 2,
        variants: <({String field, CommitResult value})>[
          (field: 'message', value: _commitResult(message: 'other')),
          (field: 'questionIds', value: _commitResult(questionIds: <String>[])),
        ],
      );
    });

    test('`RosterStudent`', () {
      _equalAndDistinct('RosterStudent', _rosterStudent(), _rosterStudent());
      _differsInEveryField(
        'RosterStudent',
        _rosterStudent(),
        fields: 8,
        variants: <({String field, RosterStudent value})>[
          (field: 'userId', value: _rosterStudent(userId: 'other')),
          (field: 'fullName', value: _rosterStudent(fullName: 'Someone Else')),
          (field: 'preferredLang', value: _rosterStudent(preferredLang: 'ar')),
          (field: 'totalPoints', value: _rosterStudent(totalPoints: 90)),
          (field: 'currentStreak', value: _rosterStudent(currentStreak: 7)),
          (
            field: 'pointsEarnedToday',
            value: _rosterStudent(pointsEarnedToday: 20),
          ),
          (
            field: 'completedToday',
            value: _rosterStudent(completedToday: false),
          ),
          (
            field: 'questionsProgress',
            value: _rosterStudent(questionsProgress: '5/5'),
          ),
        ],
      );
    });

    test('`ServantReport`', () {
      _equalAndDistinct('ServantReport', _servantReport(), _servantReport());
      _differsInEveryField(
        'ServantReport',
        _servantReport(),
        fields: 5,
        variants: <({String field, ServantReport value})>[
          (field: 'groupId', value: _servantReport(groupId: 4)),
          (
            field: 'reportDate',
            value: _servantReport(reportDate: '2026-10-22'),
          ),
          (field: 'totalStudents', value: _servantReport(totalStudents: 9)),
          (field: 'completedCount', value: _servantReport(completedCount: 0)),
          (
            field: 'students',
            value: _servantReport(students: <RosterStudent>[]),
          ),
        ],
      );
    });

    test('`CommitQuestionsParams`', () {
      _equalAndDistinct(
        'CommitQuestionsParams',
        _commitParams(),
        _commitParams(),
      );
      _differsInEveryField(
        'CommitQuestionsParams',
        _commitParams(),
        fields: 2,
        variants: <({String field, CommitQuestionsParams value})>[
          (field: 'readingId', value: _commitParams(readingId: 'other')),
          (
            field: 'questions',
            value: _commitParams(questions: <QuestionDraft>[]),
          ),
        ],
      );
    });

    test('`GenerateAiDraftParams`', () {
      _equalAndDistinct(
        'GenerateAiDraftParams',
        _draftParams(),
        _draftParams(),
      );
      _differsInEveryField(
        'GenerateAiDraftParams',
        _draftParams(),
        fields: 2,
        variants: <({String field, GenerateAiDraftParams value})>[
          (field: 'readingId', value: _draftParams(readingId: 'other')),
          (field: 'type', value: _draftParams(type: QuestionType.trueFalse)),
        ],
      );
    });

    test('`DailyReportQuery`', () {
      _equalAndDistinct('DailyReportQuery', _reportQuery(), _reportQuery());
      _differsInEveryField(
        'DailyReportQuery',
        _reportQuery(),
        fields: 2,
        variants: <({String field, DailyReportQuery value})>[
          (field: 'groupId', value: _reportQuery(groupId: 4)),
          (field: 'date', value: _reportQuery(date: '2026-10-22')),
        ],
      );
    });
  });

  group('the servant portal\'s states', () {
    test('`ServantReportState`', () {
      _equalAndDistinct(
        'ServantReportState',
        _servantReportState(),
        _servantReportState(),
      );
      _differsInEveryField(
        'ServantReportState',
        _servantReportState(),
        fields: 6,
        variants: <({String field, ServantReportState value})>[
          (
            field: 'status',
            value: _servantReportState(status: ServantReportStatus.ready),
          ),
          (field: 'groupIdText', value: _servantReportState(groupIdText: '4')),
          (
            field: 'dateText',
            value: _servantReportState(dateText: '2026-10-22'),
          ),
          (
            field: 'report',
            value: _servantReportState(report: _servantReport()),
          ),
          (field: 'failure', value: _servantReportState(failure: _failure())),
          (
            field: 'formError',
            value: _servantReportState(
              formError: ServantReportFormError.invalidGroupId,
            ),
          ),
        ],
      );
    });

    test('`ScheduleReadingForm`', () {
      _equalAndDistinct(
        'ScheduleReadingForm',
        _scheduleForm(),
        _scheduleForm(),
      );
      _differsInEveryField(
        'ScheduleReadingForm',
        _scheduleForm(),
        fields: 9,
        variants: <({String field, ScheduleReadingForm value})>[
          (field: 'groupIdsText', value: _scheduleForm(groupIdsText: '4')),
          (
            field: 'scheduledDateText',
            value: _scheduleForm(scheduledDateText: '2026-10-22'),
          ),
          (field: 'bookNumberText', value: _scheduleForm(bookNumberText: '44')),
          (
            field: 'startChapterText',
            value: _scheduleForm(startChapterText: '4'),
          ),
          (field: 'startVerseText', value: _scheduleForm(startVerseText: '2')),
          (field: 'endChapterText', value: _scheduleForm(endChapterText: '5')),
          (field: 'endVerseText', value: _scheduleForm(endVerseText: '6')),
          (
            field: 'excludedVersesText',
            value: _scheduleForm(excludedVersesText: '3:2'),
          ),
          (
            field: 'generateAiQuestions',
            value: _scheduleForm(generateAiQuestions: true),
          ),
        ],
      );
    });

    test('`ScheduleReadingState`', () {
      _equalAndDistinct(
        'ScheduleReadingState',
        _scheduleReadingState(),
        _scheduleReadingState(),
      );
      _differsInEveryField(
        'ScheduleReadingState',
        _scheduleReadingState(),
        fields: 6,
        variants: <({String field, ScheduleReadingState value})>[
          (
            field: 'status',
            value: _scheduleReadingState(
              status: ScheduleReadingStatus.submitting,
            ),
          ),
          (
            field: 'form',
            value: _scheduleReadingState(
              form: _scheduleForm(groupIdsText: '4'),
            ),
          ),
          (
            field: 'result',
            value: _scheduleReadingState(result: _scheduleResult()),
          ),
          (field: 'failure', value: _scheduleReadingState(failure: _failure())),
          (
            field: 'formError',
            value: _scheduleReadingState(
              formError: ScheduleReadingFormError.reversedRange,
            ),
          ),
          (
            field: 'formField',
            value: _scheduleReadingState(
              formField: ScheduleReadingField.startChapter,
            ),
          ),
        ],
      );
    });

    test('`QuestionAuthoringState`', () {
      _equalAndDistinct(
        'QuestionAuthoringState',
        _questionAuthoringState(),
        _questionAuthoringState(),
      );
      _differsInEveryField(
        'QuestionAuthoringState',
        _questionAuthoringState(),
        fields: 8,
        variants: <({String field, QuestionAuthoringState value})>[
          (
            field: 'status',
            value: _questionAuthoringState(
              status: QuestionAuthoringStatus.working,
            ),
          ),
          (
            field: 'readingId',
            value: _questionAuthoringState(readingId: 'reading-2'),
          ),
          (
            field: 'draft',
            value: _questionAuthoringState(draft: _questionDraft()),
          ),
          (
            field: 'commitResult',
            value: _questionAuthoringState(commitResult: _commitResult()),
          ),
          (
            field: 'failure',
            value: _questionAuthoringState(failure: _failure()),
          ),
          (
            field: 'formError',
            value: _questionAuthoringState(
              formError: QuestionAuthoringFormError.emptyPrompt,
            ),
          ),
          (
            field: 'pointsText',
            value: _questionAuthoringState(pointsText: '20'),
          ),
          (
            field: 'sortOrderText',
            value: _questionAuthoringState(sortOrderText: '2'),
          ),
        ],
      );
    });
  });

  group('auth', () {
    test('`LoginCredentials`', () {
      _equalAndDistinct('LoginCredentials', _credentials(), _credentials());
      _differsInEveryField(
        'LoginCredentials',
        _credentials(),
        fields: 2,
        variants: <({String field, LoginCredentials value})>[
          (field: 'email', value: _credentials(email: 'a@b.co')),
          (field: 'password', value: _credentials(password: 'another-secret')),
        ],
        note:
            'the secret IS in the equality contract — only printing is masked, '
            'and `secret_masking_test.dart` is what says so',
      );
    });

    test('`LoginValidation`', () {
      _equalAndDistinct('LoginValidation', _valid(), _valid());
      _differsInEveryField(
        'LoginValidation',
        _valid(),
        fields: 2,
        variants: <({String field, LoginValidation value})>[
          (field: 'emailError', value: _invalid()),
          (field: 'passwordError', value: _invalid()),
        ],
        note:
            'it holds MESSAGES about a password, never a password, which is '
            'why the secret gate\'s scan correctly reports nothing here',
      );
    });

    test('`AuthState`', () {
      _equalAndDistinct('AuthState', _authState(), _authState());
      _differsInEveryField(
        'AuthState',
        _authState(),
        fields: 11,
        variants: <({String field, AuthState value})>[
          (
            field: 'status',
            value: _authState(status: AuthSessionStatus.unknown),
          ),
          (field: 'email', value: _authState(email: 'other@example.com')),
          (field: 'password', value: _authState(password: 'another-secret')),
          (
            field: 'isPasswordVisible',
            value: _authState(isPasswordVisible: true),
          ),
          (field: 'emailTouched', value: _authState(emailTouched: true)),
          (field: 'passwordTouched', value: _authState(passwordTouched: true)),
          (
            field: 'emailError',
            value: _authState().withFormError(_requiredMessage()),
          ),
          (
            field: 'passwordError',
            value: _authState().withFormError(_shortMessage()),
          ),
          (field: 'formError', value: _authState().withFormError('boom')),
          (field: 'session', value: _authState(session: _session())),

          (field: 'role', value: _authState(role: UserRole.adminServant)),
        ],
        note:
            'the four nullable fields are reachable ONLY through the writers — '
            '`copyWith` is switched off — so these four variants go through '
            '`withFormError`, which is the mechanical half of that decision',
      );

      _equalAndDistinct(
        'AuthState',
        _authState().withFormError('boom').withFormError(null),
        _authState(),
        reason:
            'clearing a field with the one writer that may leaves a state that '
            'compares equal to the pristine one',
      );
    });
  });

  group('states', () {
    test('`HomeState`', () {
      _equalAndDistinct('HomeState', _homeState(), _homeState());
      _differsInEveryField(
        'HomeState',
        _homeState(),
        fields: 10,
        variants: <({String field, HomeState value})>[
          (
            field: 'readingStatus',
            value: _homeState(readingStatus: HomeSectionStatus.failed),
          ),
          (
            field: 'streakStatus',
            value: _homeState(streakStatus: HomeSectionStatus.failed),
          ),
          (
            field: 'readerStatus',
            value: _homeState(readerStatus: HomeSectionStatus.failed),
          ),
          (
            field: 'greetingPeriod',
            value: _homeState().withGreetingPeriod(GreetingPeriod.evening),
          ),
          (field: 'readerName', value: _homeState(readerName: 'Someone')),
          (field: 'readerInitials', value: _homeState(readerInitials: 'XX')),
          (field: 'reading', value: _homeState(reading: _today())),
          (
            field: 'readingFailure',
            value: _homeState().withReading(
              status: HomeSectionStatus.failed,
              reading: null,
              failure: _failure(),
            ),
          ),
          (field: 'streak', value: _homeState(streak: _streak())),
          (
            field: 'streakFailure',
            value: _homeState().withStreak(
              status: HomeSectionStatus.failed,
              streak: null,
              failure: _failure(),
            ),
          ),
        ],
        note:
            'the three nullable fields are reachable through the three whole-state '
            'writers, which is why `copyWith` is switched off on this class',
      );
    });

    test('`QuizState`', () {
      _equalAndDistinct('QuizState', _quizState(), _quizState());
      _differsInEveryField(
        'QuizState',
        _quizState(),
        fields: 5,
        variants: <({String field, QuizState value})>[
          (field: 'status', value: _quizState(status: QuizStatus.loading)),
          (field: 'session', value: _quizState(session: _session_())),
          (field: 'currentIndex', value: _quizState(currentIndex: 1)),
          (field: 'failure', value: _quizState(failure: _failure())),
          (field: 'lastResult', value: _quizState(lastResult: _submit())),
        ],
      );
    });

    test('`ReadingState`', () {
      _equalAndDistinct('ReadingState', _readingState(), _readingState());
      _differsInEveryField(
        'ReadingState',
        _readingState(),
        fields: 4,
        variants: <({String field, ReadingState value})>[
          (field: 'status', value: _readingState(status: ReadingStatus.failed)),
          (field: 'scripture', value: _readingState(scripture: _passage())),
          (field: 'failure', value: _readingState(failure: _failure())),
          (
            field: 'textSizePanelOpen',
            value: _readingState(textSizePanelOpen: true),
          ),
        ],
      );
    });

    test('`UserSettings`', () {
      _equalAndDistinct('UserSettings', _userSettings(), _userSettings());
      _differsInEveryField(
        'UserSettings',
        _userSettings(),
        fields: 6,
        variants: <({String field, UserSettings value})>[
          (
            field: 'themeMode',
            value: _userSettings(themeMode: AppThemeMode.light),
          ),
          (field: 'fontStep', value: _userSettings(fontStep: 5)),
          (
            field: 'language',
            value: _userSettings(language: ReadingLanguage.arabic),
          ),
          (field: 'reducedMotion', value: _userSettings(reducedMotion: true)),
          (field: 'veilWitnesses', value: _userSettings(veilWitnesses: true)),
          (field: 'showPodium', value: _userSettings(showPodium: false)),
        ],
      );
    });

    test(
      '`UserSettings.language` is clearable, and clearing it is not identity',
      () {
        final UserSettings arabic = _userSettings(
          language: ReadingLanguage.arabic,
        );
        expect(
          arabic.copyWith(),
          arabic,
          reason: 'omitting the argument keeps it',
        );
        expect(
          arabic.copyWith(language: null),
          _userSettings(),
          reason:
              'passing the sentinel CLEARS it. This is the half a hand-written '
              '`copyWith` with `language ?? this.language` could not express, and it '
              'is what makes "follow the platform" reachable after a choice.',
        );
      },
    );

    test('`SettingsState`', () {
      _equalAndDistinct('SettingsState', _settingsState(), _settingsState());
      _differsInEveryField(
        'SettingsState',
        _settingsState(),
        fields: 3,
        variants: <({String field, SettingsState value})>[
          (
            field: 'status',
            value: _settingsState(status: SettingsStatus.loading),
          ),
          (
            field: 'settings',
            value: _settingsState(
              settings: _userSettings(themeMode: AppThemeMode.system),
            ),
          ),
          (field: 'failure', value: _settingsState(failure: _failure())),
        ],
      );
    });
  });

  group('events', () {
    test('the eight events that carry a field', () {
      _differsInEveryField(
        'AuthEmailChanged',
        AuthEmailChanged(_text('a@example.com')),
        fields: 1,
        variants: <({String field, AuthEmailChanged value})>[
          (field: 'email', value: AuthEmailChanged(_text('b@example.com'))),
        ],
      );
      _equalAndDistinct(
        'AuthEmailChanged',
        AuthEmailChanged(_text('a@example.com')),
        AuthEmailChanged(_text('a@example.com')),
      );

      _differsInEveryField(
        'AuthPasswordChanged',
        AuthPasswordChanged(_text('one secret')),
        fields: 1,
        variants: <({String field, AuthPasswordChanged value})>[
          (
            field: 'password',
            value: AuthPasswordChanged(_text('another secret')),
          ),
        ],
        note:
            'the generated `==` carries the secret; the hand-written `toString` is '
            'what keeps it out of the log, and those are two different members',
      );
      _equalAndDistinct(
        'AuthPasswordChanged',
        AuthPasswordChanged(_text('one secret')),
        AuthPasswordChanged(_text('one secret')),
      );

      _oneFieldEvent<HomeStarted>(
        'HomeStarted',
        () => HomeStarted(_language()),
        () => HomeStarted(_arabic()),
      );
      _oneFieldEvent<HomeRetried>(
        'HomeRetried',
        () => HomeRetried(_language()),
        () => HomeRetried(_arabic()),
      );
      _oneFieldEvent<QuizStarted>(
        'QuizStarted',
        () => QuizStarted(_language()),
        () => QuizStarted(_arabic()),
      );
      _oneFieldEvent<QuizRetried>(
        'QuizRetried',
        () => QuizRetried(_language()),
        () => QuizRetried(_arabic()),
      );
      _oneFieldEvent<QuizOptionSelected>(
        'QuizOptionSelected',
        () => QuizOptionSelected(_text('A')),
        () => QuizOptionSelected(_text('B')),
      );

      _oneFieldEvent<AuthRoleChanged>(
        'AuthRoleChanged',
        () => AuthRoleChanged(_role(UserRole.kid)),
        () => AuthRoleChanged(_role(UserRole.adminServant)),
      );
    });

    test('the seven field-less events are told apart by their type', () {
      final Set<Object> seven = <Object>{
        const AuthStarted(),
        const AuthPasswordVisibilityToggled(),
        const AuthSubmitted(),
        const AuthSignedOut(),
        const HomeCleared(),
        const QuizAnswerChecked(),
        const QuizAdvanced(),
      };
      expect(
        seven,
        hasLength(7),
        reason:
            'a Set of seven that holds seven elements, so no two of them are '
            'equal — which is the only claim a field-less event can carry',
      );
      expect(
        const AuthStarted(),
        isNot(equals(const AuthSubmitted())),
        reason: 'and named, so a failure says which pair',
      );
      expect(const QuizAnswerChecked(), isNot(equals(const QuizAdvanced())));
      expect(const QuizAdvanced(), isNot(equals(const QuizAnswerChecked())));
    });
  });

  group('the coverage is not vacuous', () {
    test('every type asserted above is one freezed declares', () {
      final Set<String> converted = freezedTypeNamesInLib();
      expect(
        converted,
        hasLength(62),
        reason:
            'the converted set moved. 25 classes, 15 events and 3 sealed bases is '
            'what it now holds: the migration produced 17 classes, Phase 9 added '
            '`UserSettings` and `SettingsState`, Phase 1 added '
            '`LeaderboardRow`, `LeaderboardStanding`, `LeaderboardBoard`, '
            '`LeaderboardQuery` and `LeaderboardState`, Phase 3 added '
            '`SkyEntry` and `SkyState`, and Phase 5.2 added `StreakHistoryEntry` '
            'and `LibraryBook` — the last of which is the first freezed type '
            'under `features/` whose equality is a *fiction\'s* equality, '
            'because the catalogue is ADR-0022\'s invented data behind a port. '
            '**46 → 47 in the servant portal\'s Task 1**, for `AuthRoleChanged` — '
            'the event that carries the role the reader chose on the login form. '
            '**58 → 62 in the servant portal\'s Task 4**, for the three cubit '
            'states and the form object — `ServantReportState`, '
            '`ScheduleReadingForm`, `ScheduleReadingState` and '
            '`QuestionAuthoringState`. **Two of the three states are '
            '`@Freezed(copyWith: false)`**, so the sweep below is the only thing '
            'that can see a field a partial writer would have skipped. '
            '**47 → 58 in the servant portal\'s Task 3**, for that feature\'s '
            '**eleven**: eight entities (`ExcludedVerse`, `ReadingSchedule`, '
            '`ScheduleResult`, `QuestionOption`, `QuestionDraft`, '
            '`CommitResult`, `RosterStudent`, `ServantReport`) and three params '
            'objects (`CommitQuestionsParams`, `GenerateAiDraftParams`, '
            '`DailyReportQuery`). '
            'If this number moved, the migration or the phase moved and this '
            'file has to be told',
      );
      for (final String name in _assertedTypeNames) {
        expect(
          converted,
          contains(name),
          reason:
              '$name is asserted here but lib/ does not say freezed owns it',
        );
      }
    });

    test('and every type freezed owns is asserted above', () {
      final Set<String> missing = freezedTypeNamesInLib().difference(
        _assertedTypeNames,
      );
      expect(
        missing,
        isEmpty,
        reason:
            'these classes are converted and nothing in this file checks their '
            'equality. Add them: a missing name is a hole in the gate, not a '
            'detail',
      );
    });
  });
}

void _equalAndDistinct<T extends Object>(
  String label,
  T a,
  T b, {
  String? reason,
}) {
  expect(
    identical(a, b),
    isFalse,
    reason:
        '$label: the two operands are the same object, so every assertion '
        'after this one is vacuous',
  );
  expect(a, b, reason: reason ?? '$label: structurally equal is equal');
  expect(
    a.hashCode,
    b.hashCode,
    reason: '$label: equal values must hash alike, or a Set holds two of them',
  );
}

void _differsInEveryField<T extends Object>(
  String label,
  T base, {
  required int fields,
  required List<({String field, T value})> variants,
  String? note,
}) {
  expect(
    variants,
    hasLength(fields),
    reason:
        '$label declares $fields fields and this list names ${variants.length}. '
        'One variant per field, or the "a missed field is invisible" half of '
        'this gate has a hole in it',
  );
  final List<String> missed = <String>[
    for (final ({String field, T value}) variant in variants)
      if (base == variant.value) '`${variant.field}`',
  ];
  expect(
    missed,
    isEmpty,
    reason:
        '$label: changing ${missed.join(', ')} left two instances EQUAL. A `==` '
        'that forgot a field passes the equality check above and fails this one'
        '${note == null ? '' : ' — $note'}',
  );
}

void _oneFieldEvent<T extends Object>(
  String label,
  T Function() build,
  T Function() other,
) {
  _equalAndDistinct(label, build(), build());
  _differsInEveryField<T>(
    label,
    build(),
    fields: 1,
    variants: <({String field, T value})>[
      (field: _onlyFieldOf(build()), value: other()),
    ],
  );
}

String _onlyFieldOf(Object event) {
  if (event is AuthEmailChanged) return 'email';
  if (event is AuthPasswordChanged) return 'password';
  if (event is AuthRoleChanged) return 'role';
  if (event is HomeStarted) return 'language';
  if (event is HomeRetried) return 'language';
  if (event is QuizStarted) return 'language';
  if (event is QuizRetried) return 'language';
  if (event is QuizOptionSelected) return 'letter';
  throw StateError('no field name is known for $event');
}

const Set<String> _assertedTypeNames = <String>{
  'JourneyState',

  'ServantReportState',
  'ScheduleReadingForm',
  'ScheduleReadingState',
  'QuestionAuthoringState',

  'Verse',
  'ScriptureText',
  'TodayReading',
  'Question',
  'StreakSummary',

  'SkyEntry',

  'StreakHistoryEntry',
  'LibraryBook',

  'SkyState',

  'LeaderboardRow',
  'LeaderboardStanding',
  'LeaderboardBoard',
  'LeaderboardQuery',
  'LeaderboardState',
  'SubmitResult',
  'AuthSession',
  'QuizAnswer',
  'QuizSession',
  'RefreshedQuestions',
  'SubmitAnswerParams',
  'LoginCredentials',
  'LoginValidation',
  'AuthState',
  'HomeState',
  'QuizState',
  'ReadingState',

  'UserSettings',
  'SettingsState',

  'AuthEmailChanged',
  'AuthPasswordChanged',
  'HomeStarted',
  'HomeRetried',
  'QuizStarted',
  'QuizRetried',
  'QuizOptionSelected',

  'AuthStarted',
  'AuthPasswordVisibilityToggled',
  'AuthSubmitted',
  'AuthSignedOut',
  'HomeCleared',
  'QuizAnswerChecked',
  'QuizAdvanced',

  'AuthRoleChanged',

  'ExcludedVerse',
  'ReadingSchedule',
  'ScheduleResult',
  'QuestionOption',
  'QuestionDraft',
  'CommitResult',
  'RosterStudent',
  'ServantReport',
  'CommitQuestionsParams',
  'GenerateAiDraftParams',
  'DailyReportQuery',

  'AuthEvent',
  'HomeEvent',
  'QuizEvent',
};

Verse _verse({
  int bookNumber = 43,
  int chapter = 3,
  int number = 1,
  String text = 'In the beginning',
  String? textClean,
}) => Verse(
  bookNumber: _int(bookNumber),
  chapter: _int(chapter),
  number: _int(number),
  text: _text(text),
  textClean: textClean == null ? null : _text(textClean),
);

ScriptureText _passage({
  String readingId = 'reading-1',
  int groupId = 3,
  String scheduledDate = '2026-10-04',
  ReadingLanguage? language,
  String reference = 'John 3:1-5',
  String translation = 'NKJV (New King James Version)',
  List<Verse>? verses,
  List<Question>? questions,
  bool isFullyCompleted = true,
  int pointsEarnedToday = 10,
  int currentStreak = 4,
}) => ScriptureText(
  readingId: _text(readingId),
  groupId: _int(groupId),
  scheduledDate: _text(scheduledDate),
  language: language ?? _language(),
  reference: _text(reference),
  translation: _text(translation),
  verses: verses ?? <Verse>[_verse()],
  questions: questions ?? <Question>[_question()],
  isFullyCompleted: _bool(isFullyCompleted),
  pointsEarnedToday: _int(pointsEarnedToday),
  currentStreak: _int(currentStreak),
);

TodayReading _today({
  String readingId = 'reading-1',
  int groupId = 3,
  String scheduledDate = '2026-10-04',
  ReadingLanguage? language,
  String reference = 'John 3:1-5',
  String translation = 'NKJV (New King James Version)',
  int verseCount = 5,
  String firstVerseText = 'In the beginning',
  int questionCount = 1,
  int answeredQuestionCount = 1,
  bool isFullyCompleted = true,
  int pointsEarnedToday = 10,
  int currentStreak = 4,
}) => TodayReading(
  readingId: _text(readingId),
  groupId: _int(groupId),
  scheduledDate: _text(scheduledDate),
  language: language ?? _language(),
  reference: _text(reference),
  translation: _text(translation),
  verseCount: _int(verseCount),
  firstVerseText: _text(firstVerseText),
  questionCount: _int(questionCount),
  answeredQuestionCount: _int(answeredQuestionCount),
  isFullyCompleted: _bool(isFullyCompleted),
  pointsEarnedToday: _int(pointsEarnedToday),
  currentStreak: _int(currentStreak),
);

Question _question({
  String id = 'question-1',
  int sortOrder = 1,
  String type = 'mcq',
  String prompt = 'Who is speaking?',
  Map<String, String>? options,
  int pointsValue = 10,
  bool alreadyAnswered = false,
  String? userAnswer,
  bool? isCorrect,
}) => Question(
  id: _text(id),
  sortOrder: _int(sortOrder),
  type: _text(type),
  prompt: _text(prompt),
  options:
      options ??
      <String, String>{
        _text('A'): _text('Nicodemus'),
        _text('B'): _text('John'),
      },
  pointsValue: _int(pointsValue),
  alreadyAnswered: _bool(alreadyAnswered),
  userAnswer: userAnswer == null ? null : _text(userAnswer),
  isCorrect: isCorrect == null ? null : _bool(isCorrect),
);

StreakSummary _streak({
  int currentStreak = 0,
  int longestStreak = 6,
  String lastCompletedDate = '2026-10-03',
  StreakTodayStatus todayStatus = StreakTodayStatus.pending,
  bool todayCompleted = false,
  bool todayScheduled = true,
  int nextMilestone = 3,
  int daysToMilestone = 3,
}) => StreakSummary(
  currentStreak: _int(currentStreak),
  longestStreak: _int(longestStreak),
  lastCompletedDate: _text(lastCompletedDate),
  todayStatus: todayStatus,
  todayCompleted: _bool(todayCompleted),
  todayScheduled: _bool(todayScheduled),
  nextMilestone: _int(nextMilestone),
  daysToMilestone: _int(daysToMilestone),
);

LeaderboardRow _row({
  int rank = 1,
  int score = 80,
  String initials = 'PG',
  String userId = '22222222-2222-2222-2222-222222222222',
  String fullName = 'Peter George (Grade 6)',
  int currentStreak = 12,
}) => LeaderboardRow(
  rank: _int(rank),
  score: _int(score),
  initials: _text(initials),
  userId: _text(userId),
  fullName: _text(fullName),
  currentStreak: _int(currentStreak),
);

LeaderboardStanding _standing({int? rank = 2, int score = 50}) =>
    LeaderboardStanding(rank: rank, score: _int(score));

LeaderboardBoard _board({
  LeaderboardWindow window = LeaderboardWindow.weekly,
  int groupId = 3,
  List<LeaderboardRow>? rows,
  LeaderboardStanding? standing,
  int? cohortSize = 5,
}) => LeaderboardBoard(
  window: window,
  groupId: _int(groupId),
  rows: rows ?? <LeaderboardRow>[_row()],
  standing: standing,
  cohortSize: cohortSize,
);

LeaderboardState _leaderboardState({
  LeaderboardStatus status = LeaderboardStatus.ready,
  LeaderboardWindow window = LeaderboardWindow.weekly,
  LeaderboardBoard? board,
  Failure? failure,
  LeaderboardMetric metric = LeaderboardMetric.light,
  Set<String> cheered = const <String>{},
  String? readerName,
}) => LeaderboardState(
  status: status,
  window: window,
  board: board,
  failure: failure,
  metric: metric,
  cheered: cheered,
  readerName: readerName,
);

LeaderboardQuery _query({
  LeaderboardWindow window = LeaderboardWindow.weekly,
  int limit = 3,
}) => LeaderboardQuery(window: window, limit: _int(limit));

SubmitResult _submit({
  String questionId = 'question-1',
  bool isCorrect = true,
  int pointsEarned = 10,
  int currentTotalPoints = 40,
  int currentStreak = 0,
  int longestStreak = 6,
  bool readingCompleted = true,
}) => SubmitResult(
  questionId: _text(questionId),
  isCorrect: _bool(isCorrect),
  pointsEarned: _int(pointsEarned),
  currentTotalPoints: _int(currentTotalPoints),
  currentStreak: _int(currentStreak),
  longestStreak: _int(longestStreak),
  readingCompleted: _bool(readingCompleted),
);

AuthSession _session({
  String? userId,
  String email = 'reader@example.com',
  String displayName = 'David Mina',
  String initials = 'DM',
  UserRole role = UserRole.kid,
  DateTime? createdAt,
}) => AuthSession(
  userId: _text(userId ?? _userId()),
  email: _text(email),
  displayName: _text(displayName),
  initials: _text(initials),

  role: role,
  createdAt: createdAt ?? _firstInstant(),
);

QuizAnswer _answer({
  Question? question,
  String? selectedLetter,
  SubmitResult? verdict,
}) => QuizAnswer(
  question: question ?? _question(),
  selectedLetter: selectedLetter == null ? null : _text(selectedLetter),
  verdict: verdict,
);

QuizSession _session_({
  String readingId = 'reading-1',
  String reference = 'John 3:1-5',
  int pointsEarnedToday = 0,
  List<QuizAnswer>? answers,
}) => QuizSession(
  readingId: _text(readingId),
  reference: _text(reference),
  pointsEarnedToday: pointsEarnedToday,
  answers: answers ?? <QuizAnswer>[_answer()],
);

JourneyState _journeyState({
  JourneyStatus status = JourneyStatus.ready,
  AuthSession? session,
  StreakSummary? summary,
  JourneyRings? rings,
  int constellations = 0,
  int starsLit = 0,
  MedalShelf? shelf,
  Failure? failure,
}) => JourneyState(
  status: status,
  session: session ?? _session(),
  summary: summary ?? _streak(),
  rings: rings ?? _rings(),
  shelf: shelf ?? _shelf(),
  failure: failure ?? _failure(),
);

JourneyRings _rings({
  double completion = 0.25,
  int answered = 12,
  double accuracy = 0.75,
  double answeredShare = 0.5,
}) => JourneyRings(
  completion: completion,
  answered: answered,
  accuracy: accuracy,
  answeredShare: answeredShare,
);

MedalShelf _shelf({int total = 12}) =>
    MedalShelf(earned: <Medal>[Medal.firstLight], total: total);

RefreshedQuestions _refreshed({
  String readingId = 'reading-1',
  String reference = 'John 3:1-5',
  int pointsEarnedToday = 0,
  List<Question>? questions,
}) => RefreshedQuestions(
  readingId: _text(readingId),
  reference: _text(reference),
  pointsEarnedToday: pointsEarnedToday,
  questions: questions ?? <Question>[_question()],
);

SubmitAnswerParams _params({
  String readingId = 'reading-1',
  String questionId = 'question-1',
  String answer = 'A',
}) => SubmitAnswerParams(
  readingId: _text(readingId),
  questionId: _text(questionId),
  answer: _text(answer),
);

StreakHistoryEntry _historyRow({
  String readingId = 'dddddddd-dddd-dddd-dddd-dddddddddddd',
  String scheduledDate = '2026-10-03',
  int bookNumber = 43,
  String bookNameEn = 'John',
  String bookNameAr = 'يوحنا',
  String referenceEn = 'John 3:1-5',
  String referenceAr = 'يوحنا 3: 1-5',
  int totalQuestions = 5,
  int answeredQuestions = 5,
  int correctAnswers = 4,
  int pointsEarned = 40,
  bool isCompleted = false,
}) => StreakHistoryEntry(
  readingId: _text(readingId),
  scheduledDate: _text(scheduledDate),
  bookNumber: _int(bookNumber),
  bookNameEn: _text(bookNameEn),
  bookNameAr: _text(bookNameAr),
  referenceEn: _text(referenceEn),
  referenceAr: _text(referenceAr),
  totalQuestions: _int(totalQuestions),
  answeredQuestions: _int(answeredQuestions),
  correctAnswers: _int(correctAnswers),
  pointsEarned: _int(pointsEarned),
  isCompleted: _bool(isCompleted),
);

LibraryBook _libraryBook({
  String id = 'psalms',
  String nameEn = 'psalms',
  String nameAr = 'المزامير',
  LibraryCategory category = LibraryCategory.poetry,
  bool sealed = false,
  int bloomArgb = 0x8CE457D6,
  int? verseCount = 6,
}) => LibraryBook(
  id: _text(id),
  nameEn: _text(nameEn),
  nameAr: _text(nameAr),
  category: category,
  sealed: _bool(sealed),
  bloomArgb: _int(bloomArgb),
  verseCount: verseCount == null ? null : _int(verseCount),
);

LoginCredentials _credentials({
  String email = 'reader@example.com',
  String password = 'correct-horse-battery-staple',
}) => LoginCredentials(email: _text(email), password: _text(password));

LoginValidation _valid() =>
    LoginValidation(emailError: _absent(), passwordError: _absent());

LoginValidation _invalid() => LoginValidation(
  emailError: _text(_requiredMessage()),
  passwordError: _text(_shortMessage()),
);

AuthState _authState({
  AuthSessionStatus status = AuthSessionStatus.signedOut,
  String email = 'reader@example.com',
  String password = 'correct-horse-battery-staple',
  bool isPasswordVisible = false,
  bool emailTouched = false,
  bool passwordTouched = false,
  AuthSession? session,
  UserRole role = UserRole.kid,
}) => AuthState(
  status: status,
  email: _text(email),
  password: _text(password),
  isPasswordVisible: _bool(isPasswordVisible),
  emailTouched: _bool(emailTouched),
  passwordTouched: _bool(passwordTouched),
  session: session,
  role: role,
);

HomeState _homeState({
  HomeSectionStatus readingStatus = HomeSectionStatus.ready,
  HomeSectionStatus streakStatus = HomeSectionStatus.ready,
  HomeSectionStatus readerStatus = HomeSectionStatus.ready,
  String? readerName,
  String? readerInitials,
  TodayReading? reading,
  StreakSummary? streak,
}) => HomeState(
  readingStatus: readingStatus,
  streakStatus: streakStatus,
  readerStatus: readerStatus,
  readerName: readerName == null ? null : _text(readerName),
  readerInitials: readerInitials == null ? null : _text(readerInitials),
  reading: reading,
  streak: streak,
);

QuizState _quizState({
  QuizStatus status = QuizStatus.ready,
  QuizSession? session,
  int currentIndex = 0,
  Failure? failure,
  SubmitResult? lastResult,
}) => QuizState(
  status: status,
  session: session,
  currentIndex: _int(currentIndex),
  failure: failure,
  lastResult: lastResult,
);

ReadingState _readingState({
  ReadingStatus status = ReadingStatus.ready,
  ScriptureText? scripture,
  Failure? failure,
  bool textSizePanelOpen = false,
}) => ReadingState(
  status: status,
  scripture: scripture,
  failure: failure,
  textSizePanelOpen: _bool(textSizePanelOpen),
);

UserSettings _userSettings({
  AppThemeMode themeMode = AppThemeMode.dark,
  int fontStep = kDefaultFontStep,
  ReadingLanguage? language,
  bool reducedMotion = false,
  bool veilWitnesses = false,
  bool showPodium = true,
}) => UserSettings(
  themeMode: themeMode,
  fontStep: _int(fontStep),
  language: language,
  reducedMotion: _bool(reducedMotion),
  veilWitnesses: _bool(veilWitnesses),
  showPodium: _bool(showPodium),
);

SettingsState _settingsState({
  SettingsStatus status = SettingsStatus.ready,
  UserSettings? settings,
  Failure? failure,
}) => SettingsState(
  status: status,
  settings: settings ?? _userSettings(),
  failure: failure,
);

String _userId() => '11111111-1111-4111-8111-111111111111';

String _otherUserId() => '22222222-2222-4222-8222-222222222222';

DateTime _firstInstant() => DateTime.utc(2026, 10, 4);

DateTime _laterInstant() => DateTime.utc(2026, 10, 5);

ExcludedVerse _excludedVerse({int chapter = 3, int verse = 2}) =>
    ExcludedVerse(chapter: _int(chapter), verse: _int(verse));

ReadingSchedule _schedule({
  List<int>? groupIds,
  String scheduledDate = '2026-10-21',
  int bookNumber = 43,
  int startChapter = 3,
  int startVerse = 1,
  int? endChapter = 4,
  int endVerse = 5,
  List<ExcludedVerse>? excludedVerses,
  bool generateAiQuestions = false,
}) => ReadingSchedule(
  groupIds: groupIds ?? <int>[_int(3)],
  scheduledDate: _text(scheduledDate),
  bookNumber: _int(bookNumber),
  startChapter: _int(startChapter),
  startVerse: _int(startVerse),
  endChapter: endChapter == null ? null : _int(endChapter),
  endVerse: _int(endVerse),
  excludedVerses: excludedVerses ?? <ExcludedVerse>[_excludedVerse()],
  generateAiQuestions: _bool(generateAiQuestions),
);

ScheduleResult _scheduleResult({
  String message = 'Successfully scheduled reading for 1 groups',
  List<String>? readingIds,
}) => ScheduleResult(
  message: _text(message),
  readingIds: readingIds ?? <String>[_text('reading-1')],
);

QuestionOption _option({String ar = 'الخيار أ', String en = 'Option A'}) =>
    QuestionOption(ar: _text(ar), en: _text(en));

QuestionDraft _questionDraft({
  QuestionType type = QuestionType.mcq,
  String promptAr = 'سؤال',
  String promptEn = 'A question',
  Map<String, QuestionOption>? options,
  String correctAnswer = 'A',
  int pointsValue = 10,
  int sortOrder = 1,
  bool isApproved = true,
}) => QuestionDraft(
  type: type,
  promptAr: _text(promptAr),
  promptEn: _text(promptEn),
  options: options ?? <String, QuestionOption>{_text('A'): _option()},
  correctAnswer: _text(correctAnswer),
  pointsValue: _int(pointsValue),
  sortOrder: _int(sortOrder),
  isApproved: _bool(isApproved),
);

CommitResult _commitResult({
  String message = 'Committed 1 questions for reading',
  List<String>? questionIds,
}) => CommitResult(
  message: _text(message),
  questionIds: questionIds ?? <String>[_text('question-1')],
);

RosterStudent _rosterStudent({
  String userId = '11111111-1111-1111-1111-111111111111',
  String fullName = 'David Mina',
  String preferredLang = 'en',
  int totalPoints = 40,
  int currentStreak = 4,
  int pointsEarnedToday = 10,
  bool completedToday = true,
  String questionsProgress = '3/5',
}) => RosterStudent(
  userId: _text(userId),
  fullName: _text(fullName),
  preferredLang: _text(preferredLang),
  totalPoints: _int(totalPoints),
  currentStreak: _int(currentStreak),
  pointsEarnedToday: _int(pointsEarnedToday),
  completedToday: _bool(completedToday),
  questionsProgress: _text(questionsProgress),
);

ServantReport _servantReport({
  int groupId = 3,
  String reportDate = '2026-10-21',
  int totalStudents = 2,
  int completedCount = 1,
  List<RosterStudent>? students,
}) => ServantReport(
  groupId: _int(groupId),
  reportDate: _text(reportDate),
  totalStudents: _int(totalStudents),
  completedCount: _int(completedCount),
  students: students ?? <RosterStudent>[_rosterStudent()],
);

CommitQuestionsParams _commitParams({
  String readingId = 'reading-1',
  List<QuestionDraft>? questions,
}) => CommitQuestionsParams(
  readingId: _text(readingId),
  questions: questions ?? <QuestionDraft>[_questionDraft()],
);

GenerateAiDraftParams _draftParams({
  String readingId = 'reading-1',
  QuestionType type = QuestionType.mcq,
}) => GenerateAiDraftParams(readingId: _text(readingId), type: type);

DailyReportQuery _reportQuery({int groupId = 3, String date = '2026-10-21'}) =>
    DailyReportQuery(groupId: _int(groupId), date: _text(date));

ServantReportState _servantReportState({
  ServantReportStatus status = ServantReportStatus.idle,
  String groupIdText = '3',
  String dateText = '2026-10-21',
  ServantReport? report,
  Failure? failure,
  ServantReportFormError? formError,
}) => ServantReportState(
  status: status,
  groupIdText: _text(groupIdText),
  dateText: _text(dateText),
  report: report,
  failure: failure,
  formError: formError,
);

ScheduleReadingForm _scheduleForm({
  String groupIdsText = '3',
  String scheduledDateText = '2026-10-21',
  String bookNumberText = '43',
  String startChapterText = '3',
  String startVerseText = '1',
  String endChapterText = '',
  String endVerseText = '5',
  String excludedVersesText = '',
  bool generateAiQuestions = false,
}) => ScheduleReadingForm(
  groupIdsText: _text(groupIdsText),
  scheduledDateText: _text(scheduledDateText),
  bookNumberText: _text(bookNumberText),
  startChapterText: _text(startChapterText),
  startVerseText: _text(startVerseText),
  endChapterText: _text(endChapterText),
  endVerseText: _text(endVerseText),
  excludedVersesText: _text(excludedVersesText),
  generateAiQuestions: _bool(generateAiQuestions),
);

ScheduleReadingState _scheduleReadingState({
  ScheduleReadingStatus status = ScheduleReadingStatus.idle,
  ScheduleReadingForm? form,
  ScheduleResult? result,
  Failure? failure,
  ScheduleReadingFormError? formError,
  ScheduleReadingField? formField,
}) => ScheduleReadingState(
  status: status,
  form: form ?? _scheduleForm(),
  result: result,
  failure: failure,
  formError: formError,
  formField: formField,
);

QuestionAuthoringState _questionAuthoringState({
  QuestionAuthoringStatus status = QuestionAuthoringStatus.ready,
  String readingId = 'reading-1',
  QuestionDraft? draft,
  CommitResult? commitResult,
  Failure? failure,
  QuestionAuthoringFormError? formError,
  String pointsText = '10',
  String sortOrderText = '1',
}) => QuestionAuthoringState(
  status: status,
  readingId: _text(readingId),
  draft: draft,
  commitResult: commitResult,
  failure: failure,
  formError: formError,
  pointsText: _text(pointsText),
  sortOrderText: _text(sortOrderText),
);

Failure _failure() => Failure(
  kind: FailureKind.server,
  message: _text('boom'),
  statusCode: _int(500),
);

String _requiredMessage() => 'This field is required';

String _shortMessage() => "That password's too short";

int _int(int value) => value;

String _text(String value) => value;

bool _bool(bool value) => value;

String? _absent() => null;

ReadingLanguage _language() => ReadingLanguage.english;

ReadingLanguage _arabic() => ReadingLanguage.arabic;

UserRole _role(UserRole role) => role;
