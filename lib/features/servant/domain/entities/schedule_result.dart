import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule_result.freezed.dart';

@freezed
final class ScheduleResult with _$ScheduleResult {
  const ScheduleResult({required this.message, required this.readingIds});

  final String message;

  final List<String> readingIds;
}
