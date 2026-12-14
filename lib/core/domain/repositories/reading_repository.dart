import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';

abstract interface class ReadingRepository {
  Future<Result<TodayReading>> today({required ReadingLanguage language});

  Future<Result<ScriptureText>> todayScripture({
    required ReadingLanguage language,
  });

  Future<Result<SubmitResult>> submitAnswer({
    required String readingId,
    required String questionId,
    required String answer,
  });
}
