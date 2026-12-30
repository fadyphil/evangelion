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

  /// The pull-to-refresh arm of the same read: **the cache is bypassed**.
  ///
  /// A second use case would have been a second class with the same body and a
  /// different boolean, so this is a second **method** instead — the seam the
  /// reader's gesture crosses is still the port, and `UseCase`'s single-`call`
  /// shape is untouched (the cubit holds this concrete type, not the
  /// interface, which is why the method is reachable at all).
  Future<Result<ScriptureText>> refresh(ReadingLanguage language) =>
      _repository.todayScripture(language: language, forceRefresh: true);
}
