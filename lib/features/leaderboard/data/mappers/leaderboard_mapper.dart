import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:fpdart/fpdart.dart';

final class LeaderboardMapper {
  const LeaderboardMapper();

  static const String endpoint = '/api/v1/leaderboard';

  static String pathFor({
    required LeaderboardWindow window,
    required int limit,
  }) => '$endpoint?window=${window.code}&limit=$limit';

  static const String unknownInitials = '?';

  Result<LeaderboardBoard> map(Object? body, {required int limit}) {
    if (body is! Map<Object?, Object?>) {
      return Result<LeaderboardBoard>.left(_notAnObject(body));
    }

    final Result<int> groupId = _int(body, 'group_id');
    final Result<LeaderboardWindow> window = _window(body, 'window');

    final Result<int> totalRanked = _int(body, 'total_ranked');
    final Result<List<Object?>> rawRows = _list(body, 'leaderboard');
    final Result<LeaderboardStanding?> standing = _standing(
      body,
      'my_standing',
    );

    final Result<void> scalars = _firstFailure(<Result<Object?>>[
      groupId,
      window,
      totalRanked,
      rawRows,
      standing,
    ]);
    if (scalars case Left<Failure, void>(value: final failure)) {
      return Result<LeaderboardBoard>.left(failure);
    }

    final Result<List<LeaderboardRow>> rows = _rows(
      rawRows.getOrElse((_) => <Object?>[]),
    );
    if (rows case Left<Failure, List<LeaderboardRow>>(value: final failure)) {
      return Result<LeaderboardBoard>.left(failure);
    }

    return Result<LeaderboardBoard>.of(
      LeaderboardBoard(
        window: window.getOrElse((_) => LeaderboardWindow.weekly),
        groupId: groupId.getOrElse((_) => 0),
        rows: rows.getOrElse((_) => const <LeaderboardRow>[]),
        standing: standing.getOrElse((_) => null),
        cohortSize: cohortSizeOf(
          reportedTotal: totalRanked.getOrElse((_) => 0),
          rowsReturned: rows.valueOrElse(const <LeaderboardRow>[]).length,
          limit: limit,
        ),
      ),
    );
  }

  static int? cohortSizeOf({
    required int reportedTotal,
    required int rowsReturned,
    required int limit,
  }) {
    if (reportedTotal > rowsReturned) {
      return reportedTotal;
    }
    if (rowsReturned < limit) {
      return rowsReturned;
    }
    return null;
  }

  static final RegExp _annotationPattern = RegExp(r'\([^)]*\)');

  static final RegExp _whitespacePattern = RegExp(r'\s+');

  static String initialsOf(String fullName) {
    final String withoutAnnotations = fullName.replaceAll(
      _annotationPattern,
      ' ',
    );
    final List<String> tokens = withoutAnnotations
        .split(_whitespacePattern)
        .where((String token) => token.isNotEmpty)
        .toList();

    if (tokens.isEmpty) {
      return unknownInitials;
    }
    if (tokens.length == 1) {
      return _initialOf(tokens.first);
    }
    return '${_initialOf(tokens.first)}${_initialOf(tokens.last)}';
  }

  static String _initialOf(String token) => token.runes.isEmpty
      ? unknownInitials
      : String.fromCharCode(token.runes.first).toUpperCase();

  Result<List<LeaderboardRow>> _rows(List<Object?> raw) {
    final List<LeaderboardRow> mapped = <LeaderboardRow>[];
    for (int index = 0; index < raw.length; index++) {
      final Object? entry = raw[index];
      if (entry is! Map<Object?, Object?>) {
        return Result<List<LeaderboardRow>>.left(
          _bad('leaderboard[$index]', entry, 'a JSON object'),
        );
      }
      final Result<LeaderboardRow> row = _row(entry, index);
      if (row case Left<Failure, LeaderboardRow>(value: final failure)) {
        return Result<List<LeaderboardRow>>.left(failure);
      }
      if (row case Right<Failure, LeaderboardRow>(
        :final LeaderboardRow value,
      )) {
        mapped.add(value);
      }
    }
    return Result<List<LeaderboardRow>>.of(mapped);
  }

  Result<LeaderboardRow> _row(Map<Object?, Object?> entry, int index) {
    final String where = 'leaderboard[$index]';
    final Result<int> rank = _int(entry, 'rank', where: where);
    final Result<int> score = _int(entry, 'score', where: where);
    final Result<String> fullName = _string(entry, 'full_name', where: where);
    final Result<String> userId = _string(entry, 'userId', where: where);
    final Result<int> currentStreak = _int(
      entry,
      'current_streak',
      where: where,
    );

    final Result<void> fields = _firstFailure(<Result<Object?>>[
      rank,
      score,
      fullName,
      userId,
      currentStreak,
    ]);
    if (fields case Left<Failure, void>(value: final failure)) {
      return Result<LeaderboardRow>.left(failure);
    }

    return Result<LeaderboardRow>.of(
      LeaderboardRow(
        rank: rank.getOrElse((_) => 0),
        score: score.getOrElse((_) => 0),
        initials: initialsOf(fullName.getOrElse((_) => '')),
        userId: userId.getOrElse((_) => ''),
        fullName: fullName.getOrElse((_) => ''),
        currentStreak: currentStreak.getOrElse((_) => 0),
      ),
    );
  }

  Result<LeaderboardStanding?> _standing(
    Map<Object?, Object?> body,
    String key,
  ) {
    final Object? value = body[key];
    if (value == null) {
      return const Right<Failure, LeaderboardStanding?>(null);
    }
    if (value is! Map<Object?, Object?>) {
      return Result<LeaderboardStanding?>.left(
        _bad(key, value, 'null or a JSON object'),
      );
    }

    final Result<int?> rank = _nullableInt(value, 'rank');
    final Result<int> score = _int(value, 'score');
    final Result<void> fields = _firstFailure(<Result<Object?>>[rank, score]);
    if (fields case Left<Failure, void>(value: final failure)) {
      return Result<LeaderboardStanding?>.left(failure);
    }

    return Result<LeaderboardStanding?>.of(
      LeaderboardStanding(
        rank: rank.getOrElse((_) => null),
        score: score.getOrElse((_) => 0),
      ),
    );
  }

  Result<String> _string(
    Map<Object?, Object?> body,
    String key, {
    String? where,
  }) {
    final Object? value = body[key];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(_bad(_at(key, where), value, 'a String'));
  }

  Result<int> _int(Map<Object?, Object?> body, String key, {String? where}) {
    final Object? value = body[key];
    return value is int
        ? Result<int>.of(value)
        : Result<int>.left(_bad(_at(key, where), value, 'an int'));
  }

  static String _at(String key, String? where) =>
      where == null ? key : '$where.$key';

  Result<LeaderboardWindow> _window(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    if (value is! String) {
      return Result<LeaderboardWindow>.left(_bad(key, value, 'a String'));
    }
    final LeaderboardWindow? window = LeaderboardWindow.fromCode(value);
    return window == null
        ? Result<LeaderboardWindow>.left(
            _bad(key, value, 'one of weekly, monthly, all_time'),
          )
        : Result<LeaderboardWindow>.of(window);
  }

  Result<int?> _nullableInt(Map<Object?, Object?> body, String key) {
    if (!body.containsKey(key)) {
      return Result<int?>.left(_bad(key, null, 'an int, or an explicit null'));
    }
    final Object? value = body[key];
    if (value == null) {
      return const Right<Failure, int?>(null);
    }
    return value is int
        ? Result<int?>.of(value)
        : Result<int?>.left(_bad(key, value, 'an int or null'));
  }

  Result<List<Object?>> _list(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is List<Object?>
        ? Result<List<Object?>>.of(value)
        : Result<List<Object?>>.left(_bad(key, value, 'a list'));
  }

  Result<void> _firstFailure(List<Result<Object?>> results) {
    for (final Result<Object?> result in results) {
      if (result case Left<Failure, Object?>(value: final failure)) {
        return Result<void>.left(failure);
      }
    }
    return const Right<Failure, void>(null);
  }

  Failure _notAnObject(Object? body) => Failure(
    kind: FailureKind.serialization,
    message: switch (body) {
      null =>
        'Could not read the leaderboard: the response body was empty. A 200 with '
            'no body is what a proxy returns when it swallows the upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        'Could not read the leaderboard: the response body is an HTML document '
            '(${text.length} characters), not JSON. Something between the app and '
            'the backend answered instead of it.',
      final Object other =>
        'Could not read the leaderboard: the response body is a '
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String key, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        'Could not read the leaderboard: `$key` is '
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );
}
