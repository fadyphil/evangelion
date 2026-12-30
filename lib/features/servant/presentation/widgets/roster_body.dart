import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/servant/domain/entities/roster_student.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:evangelion/features/servant/presentation/widgets/roster_row.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class RosterBody extends StatelessWidget {
  const RosterBody({required this.report, super.key});

  final ServantReport report;

  static const ServantReport skeletonReport = ServantReport(
    groupId: 1,
    reportDate: '2026-10-28',
    totalStudents: 24,
    completedCount: 9,
    students: <RosterStudent>[
      RosterStudent(
        userId: 'bone-1',
        fullName: 'Mariam Kyriacos Samir',
        preferredLang: 'ar',
        totalPoints: 120,
        currentStreak: 12,
        pointsEarnedToday: 10,
        completedToday: true,
        questionsProgress: '3/5',
      ),
      RosterStudent(
        userId: 'bone-2',
        fullName: 'Kyriacos Girgis',
        preferredLang: 'en',
        totalPoints: 45,
        currentStreak: 3,
        pointsEarnedToday: 0,
        completedToday: false,
        questionsProgress: '1/5',
      ),
      RosterStudent(
        userId: 'bone-3',
        fullName: 'Verena David Mina',
        preferredLang: 'ar',
        totalPoints: 98,
        currentStreak: 7,
        pointsEarnedToday: 10,
        completedToday: true,
        questionsProgress: '5/5',
      ),
    ],
  );

  static const double tileGap = EvaSpacing.md;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: StatTile(
                value: strings.digits(report.totalStudents),
                label: strings.servantReportTotalStudents,
              ),
            ),
            const SizedBox(width: tileGap),
            Expanded(
              child: StatTile(
                value: strings.digits(report.completedCount),
                label: strings.servantReportCompleted,
              ),
            ),
          ],
        ),
        const SizedBox(height: tileGap),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: report.students.length,
          itemBuilder: (BuildContext context, int index) =>
              RosterRow(student: report.students[index]),
        ),
      ],
    );
  }
}
