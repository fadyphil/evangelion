import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';

/// The persisted form of a [ScriptureText]: the codec between the domain
/// entity and the JSON `ReadingCacheLocalDataSource` stores.
///
/// ## WHY A HAND-WRITTEN CODEC AND NOT FREEZED JSON
///
/// The entities are `@freezed` without `json: true`, so no `toJson` exists to
/// reuse — and turning it on would put serialization on three domain types
/// (and an enum) for one consumer. Serialization is a data-layer concern in
/// this architecture, so the mapping lives here, next to `TodayReadingMapper`,
/// and the domain types stay ignorant of storage.
///
/// ## STRICT IN, NULL OUT
///
/// [cachedPassageFromMap] returns `null` for anything that is not exactly the
/// shape [cachedPassageToMap] writes: a missing field, a wrong type, an
/// unknown language code, a malformed verse or question. A cache that guesses
/// at a half-shape passage and hands it to the reader is worse than a miss —
/// the caller treats `null` as "nothing stored" and asks the network.
///
/// `isStale` is deliberately not stored: it is derived when the passage is
/// served (see `scripture_verse.dart`), and a stored `true` would survive
/// into a fresh day unchanged.
Map<String, Object?> cachedPassageToMap(ScriptureText passage) =>
    <String, Object?>{
      'readingId': passage.readingId,
      'groupId': passage.groupId,
      'scheduledDate': passage.scheduledDate,
      'language': passage.language.code,
      'reference': passage.reference,
      'translation': passage.translation,
      'isFullyCompleted': passage.isFullyCompleted,
      'pointsEarnedToday': passage.pointsEarnedToday,
      'currentStreak': passage.currentStreak,
      'verses': <Object?>[
        for (final Verse verse in passage.verses)
          <String, Object?>{
            'bookNumber': verse.bookNumber,
            'chapter': verse.chapter,
            'number': verse.number,
            'text': verse.text,
            'textClean': verse.textClean,
          },
      ],
      'questions': <Object?>[
        for (final Question question in passage.questions)
          <String, Object?>{
            'id': question.id,
            'sortOrder': question.sortOrder,
            'type': question.type,
            'prompt': question.prompt,
            'options': question.options,
            'pointsValue': question.pointsValue,
            'alreadyAnswered': question.alreadyAnswered,
            'userAnswer': question.userAnswer,
            'isCorrect': question.isCorrect,
          },
      ],
    };

/// The inverse of [cachedPassageToMap], or `null` when [value] is not a
/// passage this build wrote — see the file doc on strictness.
ScriptureText? cachedPassageFromMap(Object? value) {
  if (value is! Map<Object?, Object?>) return null;

  final String? readingId = _stringAt(value, 'readingId');
  final int? groupId = _intAt(value, 'groupId');
  final String? scheduledDate = _stringAt(value, 'scheduledDate');
  final String? languageCode = _stringAt(value, 'language');
  final String? reference = _stringAt(value, 'reference');
  final String? translation = _stringAt(value, 'translation');
  final bool? isFullyCompleted = _boolAt(value, 'isFullyCompleted');
  final int? pointsEarnedToday = _intAt(value, 'pointsEarnedToday');
  final int? currentStreak = _intAt(value, 'currentStreak');
  final ReadingLanguage? language = languageCode == null
      ? null
      : ReadingLanguage.fromCode(languageCode);

  if (readingId == null ||
      groupId == null ||
      scheduledDate == null ||
      language == null ||
      reference == null ||
      translation == null ||
      isFullyCompleted == null ||
      pointsEarnedToday == null ||
      currentStreak == null) {
    return null;
  }

  final List<Verse>? verses = _versesAt(value, 'verses');
  final List<Question>? questions = _questionsAt(value, 'questions');
  if (verses == null || questions == null) return null;

  return ScriptureText(
    readingId: readingId,
    groupId: groupId,
    scheduledDate: scheduledDate,
    language: language,
    reference: reference,
    translation: translation,
    verses: verses,
    questions: questions,
    isFullyCompleted: isFullyCompleted,
    pointsEarnedToday: pointsEarnedToday,
    currentStreak: currentStreak,
  );
}

List<Verse>? _versesAt(Map<Object?, Object?> map, String key) {
  final Object? raw = map[key];
  if (raw is! List<Object?>) return null;

  final List<Verse> verses = <Verse>[];
  for (final Object? item in raw) {
    if (item is! Map<Object?, Object?>) return null;
    final int? bookNumber = _intAt(item, 'bookNumber');
    final int? chapter = _intAt(item, 'chapter');
    final int? number = _intAt(item, 'number');
    final String? text = _stringAt(item, 'text');
    final Object? textClean = item['textClean'];
    if (bookNumber == null ||
        chapter == null ||
        number == null ||
        text == null ||
        (textClean != null && textClean is! String)) {
      return null;
    }
    verses.add(
      Verse(
        bookNumber: bookNumber,
        chapter: chapter,
        number: number,
        text: text,
        textClean: textClean as String?,
      ),
    );
  }
  return verses;
}

List<Question>? _questionsAt(Map<Object?, Object?> map, String key) {
  final Object? raw = map[key];
  if (raw is! List<Object?>) return null;

  final List<Question> questions = <Question>[];
  for (final Object? item in raw) {
    if (item is! Map<Object?, Object?>) return null;
    final String? id = _stringAt(item, 'id');
    final int? sortOrder = _intAt(item, 'sortOrder');
    final String? type = _stringAt(item, 'type');
    final String? prompt = _stringAt(item, 'prompt');
    final Map<String, String>? options = _optionsAt(item, 'options');
    final int? pointsValue = _intAt(item, 'pointsValue');
    final bool? alreadyAnswered = _boolAt(item, 'alreadyAnswered');
    final Object? userAnswer = item['userAnswer'];
    final Object? isCorrect = item['isCorrect'];
    if (id == null ||
        sortOrder == null ||
        type == null ||
        prompt == null ||
        options == null ||
        pointsValue == null ||
        alreadyAnswered == null ||
        (userAnswer != null && userAnswer is! String) ||
        (isCorrect != null && isCorrect is! bool)) {
      return null;
    }
    questions.add(
      Question(
        id: id,
        sortOrder: sortOrder,
        type: type,
        prompt: prompt,
        options: options,
        pointsValue: pointsValue,
        alreadyAnswered: alreadyAnswered,
        userAnswer: userAnswer as String?,
        isCorrect: isCorrect as bool?,
      ),
    );
  }
  return questions;
}

Map<String, String>? _optionsAt(Map<Object?, Object?> map, String key) {
  final Object? raw = map[key];
  if (raw is! Map<Object?, Object?>) return null;

  final Map<String, String> options = <String, String>{};
  for (final MapEntry<Object?, Object?> entry in raw.entries) {
    final Object? optionKey = entry.key;
    final Object? optionValue = entry.value;
    if (optionKey is! String || optionValue is! String) return null;
    options[optionKey] = optionValue;
  }
  return options;
}

String? _stringAt(Map<Object?, Object?> map, String key) {
  final Object? value = map[key];
  return value is String ? value : null;
}

int? _intAt(Map<Object?, Object?> map, String key) {
  final Object? value = map[key];
  return value is num ? value.toInt() : null;
}

bool? _boolAt(Map<Object?, Object?> map, String key) {
  final Object? value = map[key];
  return value is bool ? value : null;
}
