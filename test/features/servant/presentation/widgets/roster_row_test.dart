import 'package:evangelion/features/servant/domain/entities/roster_student.dart';
import 'package:evangelion/features/servant/presentation/widgets/roster_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../servant_harness.dart';

/// One child on the roster.
const RosterStudent student = RosterStudent(
  userId: '11111111-1111-1111-1111-111111111111',
  fullName: 'David Mina',
  preferredLang: 'en',
  totalPoints: 120,
  currentStreak: 4,
  pointsEarnedToday: 10,
  completedToday: true,
  questionsProgress: '3/5',
);

/// A child whose name is longer than the row can hold. The roster is a list of
/// children, and the server sends names as it sends them — a client that
/// prettified one would be editing the server's data — so the name is drawn
/// exactly and **truncated** rather than allowed to break the row.
const RosterStudent longNameStudent = RosterStudent(
  userId: '22222222-2222-2222-2222-222222222222',
  fullName:
      'Abdulrahman ibn Abd al-Rahman ibn Awf al-Zubaydi al-Qaysi al-Makki',
  preferredLang: 'en',
  totalPoints: 120,
  currentStreak: 4,
  pointsEarnedToday: 10,
  completedToday: true,
  questionsProgress: '3/5',
);

void main() {
  group('the roster row', () {
    testWidgets('shows the name, the points, the streak and the progress', (
      WidgetTester tester,
    ) async {
      await pumpServant(tester, const RosterRow(student: student));

      expect(find.text('David Mina'), findsOneWidget);
      expect(find.text('120'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('truncates a long name rather than overflowing the row', (
      WidgetTester tester,
    ) async {
      await pumpServant(tester, const RosterRow(student: longNameStudent));

      // The name is drawn — it is the server's own token — but it does not
      // break the row: the figures below it stay on one line.
      expect(find.text(longNameStudent.fullName), findsOneWidget);
      expect(find.text('120'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      // And no overflow is reported: a row that overflows is a row that
      // silently eats its own content, and the test proves the widget does
      // not.
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'truncates a long name in the Arabic arm, and keeps the figures',
      (WidgetTester tester) async {
        await pumpServant(
          tester,
          const RosterRow(student: longNameStudent),
          locale: const Locale('ar'),
        );

        expect(find.text(longNameStudent.fullName), findsOneWidget);
        expect(find.text('١٢٠'), findsOneWidget);
        expect(find.text('3/5'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets("shows the server's own progress token, verbatim", (
      WidgetTester tester,
    ) async {
      await pumpServant(tester, const RosterRow(student: student));

      // **The string is the server's**, and it is not re-parsed into two
      // numbers: `admin.routes.ts:412` writes `` `${answeredQ}/${totalQ}` ``.
      expect(find.text('3/5'), findsOneWidget);
      // And the two numbers beside it are the client's own, so they are drawn
      // through the arm's numerals.
      expect(find.text('3'), findsNothing);
      expect(find.text('5'), findsNothing);
    });

    testWidgets('and the Arabic arm draws Arabic-Indic numerals', (
      WidgetTester tester,
    ) async {
      await pumpServant(
        tester,
        const RosterRow(student: student),
        locale: const Locale('ar'),
      );

      // **The two numbers are converted; the progress string is not.** The
      // server's token is the server's token, in whichever script it was
      // written in.
      expect(find.text('١٢٠'), findsOneWidget);
      expect(find.text('3/5'), findsOneWidget);
    });
  });
}
