library;

import 'dart:ui' show ImageFilter;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/layer_census.dart';

const Size kDockSurface = Size(390, 844);

void main() {
  setUp(resetServiceLocator);
  tearDown(resetServiceLocator);

  testWidgets('and the census can SEE a filter it is handed — the negative '
      'control', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: const SizedBox.expand(),
        ),
      ),
    );
    await tester.pump();

    final LayerCensus census = LayerCensus.of(tester.binding.renderViews.first);
    expect(
      census.byType,
      isNotEmpty,
      reason:
          'a census that found NO layers at all is a census that stopped '
          'working, not a screen with nothing on it. Every budget above is '
          'vacuous over an empty census, so the empty census is the failure '
          'this assertion exists to catch.',
    );
    expect(
      census.backdropFilters,
      1,
      reason:
          'the instrument is handed exactly one `BackdropFilter` and must '
          'count exactly one mounted `BackdropFilterLayer`. If this is 0 '
          'the walk does not reach the layer tree and every ceiling in this '
          'file is passing over nothing.\n${census.describe()}',
    );
  });
}
