import 'package:evangelion/features/servant/domain/entities/roster_student.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'servant_report.freezed.dart';

@freezed
final class ServantReport with _$ServantReport {
  const ServantReport({
    required this.groupId,
    required this.reportDate,
    required this.totalStudents,
    required this.completedCount,
    required this.students,
  });

  final int groupId;

  final String reportDate;

  final int totalStudents;

  final int completedCount;

  final List<RosterStudent> students;

  @override
  String toString() =>
      'ServantReport(groupId: $groupId, reportDate: $reportDate, '
      'totalStudents: $totalStudents, completedCount: $completedCount)';
}
