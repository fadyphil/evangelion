import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';

/// The reading port — `GET /readings/today/{lang}` and `POST /readings/:id/submit`.
///
/// ## [forceRefresh] IS A CACHE-CONTROL PARAMETER, NOT A SECOND ENDPOINT
///
/// A pull-to-refresh gesture means "ask the server again", and the only thing
/// that can honour it is the layer that owns the cache. Putting the flag on the
/// port keeps the decision where the data is, instead of leaking a
/// `CachedReadingRepository` type into `features/*/domain/` — the dependency
/// direction is `presentation → domain ← data`, so a use case may not name the
/// decorator that wraps the adapter.
///
/// The default is `false`, so every existing caller is unchanged: a plain read
/// may be answered from a fresh cache entry. `true` always crosses the network
/// (the decorator bypasses both the stored entry and any in-flight read) and
/// replaces whatever was cached.
///
/// Implementations that hold no cache — `DioReadingRepository`, and every fake
/// in `test/` — accept the flag and ignore it, because there is nothing for
/// them to bypass.
abstract interface class ReadingRepository {
  Future<Result<TodayReading>> today({
    required ReadingLanguage language,
    bool forceRefresh = false,
  });

  Future<Result<ScriptureText>> todayScripture({
    required ReadingLanguage language,
    bool forceRefresh = false,
  });

  Future<Result<SubmitResult>> submitAnswer({
    required String readingId,
    required String questionId,
    required String answer,
  });
}
