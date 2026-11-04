import 'package:evangelion/features/settings/domain/settings_clamps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<_Range> ranges = <_Range>[
    _Range('reach', kReachMin, kReachMax, 1, clampReach),
    _Range('glow', kGlowMin, kGlowMax, 1, clampGlow),
    _Range('touchGlow', kTouchGlowMin, kTouchGlowMax, 1, clampTouchGlow),
    _Range('hue', kHueMin, kHueMax, 1, clampHue),
    _Range(
      'focusDelaySec',
      kFocusDelaySecMin,
      kFocusDelaySecMax,
      1,
      clampFocusDelaySec,
    ),
    _Range(
      'selahLengthSec',
      kSelahLengthSecMin,
      kSelahLengthSecMax,
      kSelahLengthSecStep,
      clampSelahLengthSec,
    ),
  ];

  group('the eight ranges are the PROTOTYPE\'S, and the constants say so', () {
    test('the shader group', () {
      expect(kReachMin, 18, reason: 'eva/redesign.html:658 min="18"');
      expect(kReachMax, 110, reason: 'eva/redesign.html:658 max="110"');
      expect(kGlowMin, 40, reason: 'eva/redesign.html:659 min="40"');
      expect(kGlowMax, 130, reason: 'eva/redesign.html:659 max="130"');
      expect(kTouchGlowMin, 0, reason: 'eva/redesign.html:660 min="0"');
      expect(kTouchGlowMax, 100, reason: 'eva/redesign.html:660 max="100"');
      expect(kHueMin, 0, reason: 'eva/redesign.html:661 min="0"');
      expect(kHueMax, 360, reason: 'eva/redesign.html:661 max="360"');
    });

    test('the ritual group', () {
      expect(kFocusDelaySecMin, 2, reason: 'eva/redesign.html:683 min="2"');
      expect(kFocusDelaySecMax, 15, reason: 'eva/redesign.html:683 max="15"');
      expect(kSelahLengthSecMin, 15, reason: 'eva/redesign.html:684 min="15"');
      expect(
        kSelahLengthSecMax,
        120,
        reason: 'eva/redesign.html:684 max="120"',
      );
      expect(
        kSelahLengthSecStep,
        5,
        reason: 'eva/redesign.html:684 step="5" — the prototype\'s only step',
      );
    });

    test('and there are exactly eight of them', () {
      expect(ranges, hasLength(8));
    });
  });

  for (final _Range range in ranges) {
    group('the ${range.name} clamp', () {
      test('HOLDS every value inside its range', () {
        for (int value = range.min; value <= range.max; value += range.step) {
          expect(
            range.clamp(value),
            value,
            reason: '$value is inside ${range.name}\'s range',
          );
        }
      });

      test('PULLS UP a value below its minimum', () {
        expect(range.clamp(range.min - 1), range.min);
        expect(range.clamp(range.min - 1000), range.min);
      });

      test('PULLS DOWN a value above its maximum', () {
        expect(range.clamp(range.max + 1), range.max);
        expect(range.clamp(range.max + 1000), range.max);
      });
    });
  }

  group('and only ONE range is stepped', () {
    test('the selah steps by five and the other seven step by one', () {
      expect(
        ranges
            .where((_Range range) => range.step != 1)
            .map((_Range range) => range.name),
        <String>['selahLengthSec'],
        reason:
            '`eva/redesign.html` declares `step="5"` on exactly one slider, at :684. '
            'A second stepped range would be a range the prototype does not have.',
      );
    });
  });

  group('selahLengthSec is the only STEPPED range', () {
    test('and every reachable value is a multiple of five', () {
      for (int value = -50; value <= 200; value++) {
        final int clamped = clampSelahLengthSec(value);
        expect(
          clamped % kSelahLengthSecStep,
          0,
          reason: '$value clamped to $clamped, which is not a multiple of five',
        );
        expect(
          clamped,
          inInclusiveRange(kSelahLengthSecMin, kSelahLengthSecMax),
          reason: '$value clamped to $clamped, which is out of range',
        );
      }
    });

    test('and every multiple of five IN the range is reachable', () {
      for (
        int value = kSelahLengthSecMin;
        value <= kSelahLengthSecMax;
        value += kSelahLengthSecStep
      ) {
        expect(clampSelahLengthSec(value), value);
      }
    });

    test('and it snaps to the NEAREST multiple', () {
      expect(clampSelahLengthSec(63), 65, reason: '63 is nearer 65 than 60');
      expect(clampSelahLengthSec(62), 60, reason: '62 is nearer 60 than 65');
      expect(clampSelahLengthSec(17), 15, reason: '17 is nearer 15 than 20');
      expect(clampSelahLengthSec(18), 20, reason: '18 is nearer 20 than 15');
    });

    test('and the step is five, which the prototype declares', () {
      expect(kSelahLengthSecStep, 5);
    });
  });
}

final class _Range {
  const _Range(this.name, this.min, this.max, this.step, this.clamp);

  final String name;

  final int min;

  final int max;

  final int step;

  final int Function(int) clamp;
}
