import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/features/reading/presentation/widgets/stale_reading_chip.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/reading_harness.dart';

/// The stale notice on `/reading`: shown when the passage on screen is an
/// older persisted copy (offline past midnight), absent for a fresh one.
///
/// The repository flag is pinned in `cached_reading_repository_test.dart`;
/// this pins the screen's half — that the flag becomes the notice a reader
/// can act on, and only then.
void main() {
  testWidgets('a stale passage shows the notice', (WidgetTester tester) async {
    final ReadingHarness h = readingHarness(
      scripture: Result<ScriptureText>.of(
        liveEnglishPassage.copyWith(isStale: true),
      ),
    );
    await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

    expect(find.byType(StaleReadingChip), findsOneWidget);
    expect(find.text(AppLocalizationsEn().readingStaleNotice), findsOneWidget);
  });

  testWidgets('a fresh passage shows no notice', (WidgetTester tester) async {
    final ReadingHarness h = readingHarness();
    await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

    expect(find.byType(StaleReadingChip), findsNothing);
    expect(find.text(AppLocalizationsEn().readingStaleNotice), findsNothing);
  });
}
