import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class LoadTodayReading implements UseCase<ReadingLanguage, TodayReading> {
  const LoadTodayReading(this._repository);

  final ReadingRepository _repository;

  @override
  Future<Result<TodayReading>> call(ReadingLanguage params) =>
      _repository.today(language: params);
}
