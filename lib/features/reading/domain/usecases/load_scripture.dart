import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class LoadScripture implements UseCase<ReadingLanguage, ScriptureText> {
  const LoadScripture(this._repository);

  final ReadingRepository _repository;

  @override
  Future<Result<ScriptureText>> call(ReadingLanguage params) =>
      _repository.todayScripture(language: params);
}
