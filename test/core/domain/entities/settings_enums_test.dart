import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:flutter_test/flutter_test.dart';

/// The `CurtainShape` enum Task 5.7 put in `core/domain/`, and its `fromStored`.
///
/// ## WHY IT IS IN `core/domain/` AT ALL
///
/// `UserSettings` holds it, and `UserSettings` is in `core/domain/` — which
/// **Gate 1 holds Flutter-free**. An enum declared beside a Flutter widget could not
/// be named from `core/domain/entities/user_settings.dart` at all. That is §3's
/// placement test with two consumers on both sides of the boundary: the design
/// system draws the curtain, and the domain holds the preference.
///
/// ## AND `fromStored` ANSWERS `null` FOR AN UNKNOWN VALUE, **NEVER** A GUESS
///
/// `AppThemeMode.fromStored` is the precedent and the argument is in its own words:
/// a wrong answer is worse than no answer, because the caller can tell `null` from
/// a default and choose. A reader who chose `shafts` and whose preference was
/// mangled must not be shown a different curtain with nothing saying the
/// preference was not read. `SettingsLocalDataSource` turns the `null` into the
/// field's own default and no more, so the failure is visible exactly once — in
/// the state, as a preference that came back at its default.
///
/// ## PURE DART, AND THE TEST IS IN `test/core/domain/entities/` BECAUSE OF IT
///
/// The enum is the shared kernel's, and `core/domain/entities/` is where the
/// kernel's tests live.
void main() {
  group('`CurtainShape`', () {
    test('is exactly the prototype\'s four, in its order', () {
      // `eva/redesign.html:655` — `data-s="0"`…`data-s="3"`, and the same four
      // written as an array at `:1463` — `['top','bottom','sides','shafts'][s]`.
      // Asserted as a list and not as a set because the ORDER is what the
      // segmented control paints in.
      expect(CurtainShape.values, <CurtainShape>[
        CurtainShape.top,
        CurtainShape.bottom,
        CurtainShape.sides,
        CurtainShape.shafts,
      ]);
    });

    test('each member round-trips through its stored value', () {
      for (final CurtainShape shape in CurtainShape.values) {
        expect(CurtainShape.fromStored(shape.storedValue), shape);
      }
    });

    test('and the stored values are the ones `shared_preferences` holds', () {
      // Asserted against **literals**, not against `.name`. §4 forbids
      // `describeEnum` precisely because `.name` is a derived spelling a rename
      // would silently change — and a stored preference written by an older build
      // would then be unreadable. The doc says "spelled out rather than derived
      // from the member name"; this is the test that holds it to that.
      expect(CurtainShape.top.storedValue, 'top');
      expect(CurtainShape.bottom.storedValue, 'bottom');
      expect(CurtainShape.sides.storedValue, 'sides');
      expect(CurtainShape.shafts.storedValue, 'shafts');
    });

    test('and an unknown stored value is `null`, never a guess', () {
      expect(CurtainShape.fromStored('TOP'), isNull, reason: 'case-sensitive');
      expect(CurtainShape.fromStored(''), isNull);
      expect(CurtainShape.fromStored(' top'), isNull);
      expect(
        CurtainShape.fromStored('0'),
        isNull,
        reason: 'the index is not the name',
      );
      expect(CurtainShape.fromStored('gem'), isNull);
    });

    test('and the stored values and the member names agree', () {
      // **A coincidence, asserted because it is one.** For `CurtainShape` the
      // stored value happens to equal the member name. A member added later whose
      // name differs (`shafts` → `hangingShafts`) is where that stops being true,
      // and this is the line that makes it a decision rather than an accident.
      for (final CurtainShape shape in CurtainShape.values) {
        expect(shape.name, shape.storedValue);
      }
    });
  });
}
