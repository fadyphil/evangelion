import 'package:freezed_annotation/freezed_annotation.dart';

part 'commit_result.freezed.dart';

@freezed
final class CommitResult with _$CommitResult {
  const CommitResult({required this.message, required this.questionIds});

  final String message;

  final List<String> questionIds;
}
