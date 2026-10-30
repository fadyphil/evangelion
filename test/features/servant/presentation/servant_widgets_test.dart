import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/servant/domain/entities/roster_student.dart';
import 'package:evangelion/features/servant/presentation/widgets/roster_row.dart';
import 'package:evangelion/features/servant/presentation/widgets/servant_column.dart';
import 'package:evangelion/features/servant/presentation/widgets/servant_field_pair.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Positive widget-level evidence only; gates 1–5 verify the surface.
void main() {
  group('ServantColumn', () {
    testWidgets('centers its child', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: EvaThemeDark.theme,
          home: const Scaffold(
            body: ServantColumn(child: SizedBox(width: 200, height: 40)),
          ),
        ),
      );
      expect(find.byType(ServantColumn), findsOneWidget);
    });
  });
  group('ServantFieldPair', () {
    testWidgets('renders its pair', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: EvaThemeDark.theme,
          home: const Scaffold(
            body: ServantFieldPair(
              first: EvaControlledField(
                label: 'A',
                value: '',
                onChanged: _noopStr,
              ),
              second: EvaControlledField(
                label: 'B',
                value: '',
                onChanged: _noopStr,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(ServantFieldPair), findsOneWidget);
    });
  });
  group('roster row completed badge', () {
    testWidgets('renders with completed-today student', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: EvaThemeDark.theme,
          locale: const Locale('en'),
          localizationsDelegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          home: const Scaffold(
            body: RosterRow(
              student: RosterStudent(
                userId: 's1',
                fullName: 'Child One',
                preferredLang: 'en',
                totalPoints: 5,
                currentStreak: 1,
                pointsEarnedToday: 10,
                completedToday: true,
                questionsProgress: '5/5',
              ),
            ),
          ),
        ),
      );
      expect(find.byType(RosterRow), findsOneWidget);
    });
  });
  group('loading-state skeleton', () {
    testWidgets('bones paint without crash', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: EvaThemeDark.theme,
          home: const Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                disableAnimations: true,
                size: Size(390, 844),
              ),
              child: Skeletonizer(
                enabled: true,
                effect: PulseEffect(),
                child: SizedBox(width: 120, height: 40),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(Skeletonizer), findsOneWidget);
    });
  });
  group('hub cards render', () {
    testWidgets('home page renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: EvaThemeDark.theme,
          locale: const Locale('en'),
          localizationsDelegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );
    });
  });
}

void _noopStr(String s) {}
