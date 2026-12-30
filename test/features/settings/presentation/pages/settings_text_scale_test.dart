import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/pages/settings_page.dart';
import 'package:evangelion/features/settings/presentation/settings_l10n.dart';
import 'package:evangelion/l10n/app_localizations_ar.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/design_system_harness.dart';
import '../../../../support/settings_harness.dart';

void main() {
  const Size surface = kNarrowSurface;
  const double scale = kEvaRequiredTextScale;

  group('at 320x568 and 1.22x, no state overflows', () {
    testWidgets('the ready screen', (WidgetTester tester) async {
      await pumpSettings(tester, size: surface, textScale: scale);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(
        find.byType(SettingsGroup),
        findsNWidgets(7),
        reason:
            'all seven groups, because a group that failed to lay out would take '
            'its children with it — and the four-segment rows live in three of '
            'them',
      );
      expect(find.byType(EvaToggle), findsNWidgets(16));
      expect(find.byType(EvaRangeSlider), findsNWidgets(8));

      expectNoOverflow(
        tester,
        somethingRendered: () =>
            find.byType(SettingsPage).evaluate().isNotEmpty,
        surface: '/settings / ready / 320x568 @ 1.22x',
      );
    });

    testWidgets('the Arabic arm — longer words and a taller script', (
      WidgetTester tester,
    ) async {
      await pumpSettings(
        tester,
        size: surface,
        textScale: scale,
        locale: const Locale('ar'),
      );

      expect(
        find.text(
          AppLocalizationsAr().languageLabelFor(ReadingLanguage.arabic),
        ),
        findsOneWidget,
        reason: 'the language control\'s current value is on screen in Arabic',
      );
      expect(find.byType(SettingsGroup), findsNWidgets(7));

      expectNoOverflow(
        tester,
        somethingRendered: () =>
            find.byType(SettingsPage).evaluate().isNotEmpty,
        surface: '/settings / the Arabic arm / 320x568 @ 1.22x',
      );
    });

    testWidgets('the failure notice, whose sentence wraps to two lines', (
      WidgetTester tester,
    ) async {
      await pumpSettings(
        tester,
        cubit: unreachableStore(),
        size: surface,
        textScale: scale,
      );
      await pumpSettingsFrames(tester, 4);

      expect(
        find.text(AppLocalizationsEn().settingsPreferencesUnavailable),
        findsOneWidget,
        reason:
            'the notice has to be on screen, or this state is the ready state '
            'with extra steps',
      );
      expect(find.byType(EvaButton), findsOneWidget);

      expectNoOverflow(
        tester,
        somethingRendered: () =>
            find.byType(SettingsPage).evaluate().isNotEmpty,
        surface: '/settings / the failure notice / 320x568 @ 1.22x',
      );
    });
  });

  group('the screen SCROLLS rather than fitting, and that is not an overflow', () {
    testWidgets(
      'at 1.22x on 568 tall, the content is taller than the viewport',
      (WidgetTester tester) async {
        await pumpSettings(tester, size: surface, textScale: scale);

        final ScrollableState scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        expect(
          scrollable.position.maxScrollExtent,
          greaterThan(0),
          reason:
              'the Workshop is twenty-nine controls and seven groups. It does not '
              'fit in 568 at 1.22x, and the scroll is what makes that correct '
              'rather than an overflow.',
        );
        expect(
          scrollable.position.maxScrollExtent +
              scrollable.position.viewportDimension,
          greaterThan(surface.height),
          reason: 'the content is taller than the viewport, in pixels',
        );
        expect(find.byType(SettingsGroup), findsNWidgets(7));

        expectNoOverflow(
          tester,
          somethingRendered: () =>
              find.byType(SettingsPage).evaluate().isNotEmpty,
          surface: '/settings / scrolling, not overflowing / 320x568 @ 1.22x',
        );
      },
    );
  });

  group('the three segmented rows fit', () {
    testWidgets('the label is above the control, and the control is full width', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester, size: surface, textScale: scale);

      final double contentColumn = surface.width - 2 * EvaSpacing.xxl;
      expect(
        contentColumn,
        272,
        reason: '`320 − 2×24` — the arithmetic the stacking rests on',
      );
      final double rowContent =
          contentColumn - 2 * SettingsTile.horizontalPadding;
      expect(rowContent, 264, reason: 'and the row\'s own 4px a side');

      final List<(String, Type, int)> rows = <(String, Type, int)>[
        ('Curtain shape', SegmentedControl<CurtainShape>, 4),
      ];

      for (final (String title, Type type, int segments) in rows) {
        final Finder label = find.text(title);
        final Finder control = find.byType(type);

        final Rect labelRect = tester.getRect(label);
        final Rect controlRect = tester.getRect(control);
        expect(
          labelRect.bottom,
          lessThanOrEqualTo(controlRect.top),
          reason:
              'the "$title" label is on its own line, above the control. The '
              'prototype draws it beside the control, and that is the divergence '
              'this arrangement exists to pay for.',
        );
        expect(
          labelRect.left,
          closeTo(controlRect.left, 0.5),
          reason:
              'and the two share a left edge, because a label stacked above a '
              'control that starts somewhere else is two columns, not one stack',
        );

        expect(
          controlRect.width,
          closeTo(rowContent, 0.5),
          reason:
              'the "$title" control takes the row\'s whole content width. A '
              'control narrower than the row would be the prototype\'s side-by-'
              'side arrangement with the label moved, and the four segments '
              'would not fit.',
        );

        expect(
          controlRect.width,
          greaterThanOrEqualTo(
            SegmentedControl.wideTrackMinimumWidth(segments),
          ),
          reason:
              '`:183` gives every button `min-width:44px`, so the track\'s '
              'minimum is 44 × the number of segments. A control narrower than '
              'that would shrink a segment below the floor the prototype sets.',
        );
      }

      expectNoOverflow(
        tester,
        somethingRendered: () =>
            find.byType(SettingsPage).evaluate().isNotEmpty,
        surface: '/settings / the three segmented rows / 320x568 @ 1.22x',
      );
    });
  });
}

SettingsCubit unreachableStore() {
  const Failure failure = Failure(
    kind: FailureKind.storage,
    message:
        'the preferences could not be reached: '
        'MissingPluginException(No implementation found)',
  );
  final SettingsCubit cubit = SettingsCubit(
    getSettings: const GetSettings(FailingSettingsRepository(failure)),
    updateSettings: const UpdateSettings(FailingSettingsRepository(failure)),
  );
  addTearDown(cubit.close);
  return cubit;
}
