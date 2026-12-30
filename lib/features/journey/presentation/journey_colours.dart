library;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

const int journeyTealArgb = 0xFF3EC9B0;

const int journeyBlueArgb = 0xFF4F74FF;

const int journeyCreamArgb = 0xFFF4E3B2;

const int journeyAmberArgb = 0xFFD98E32;

const double journeyBloomAlpha = 0.5;

Color _journeyColour(int argb, double alpha) =>
    Color(argb).withValues(alpha: alpha);

Color get journeyRingTeal => _journeyColour(journeyTealArgb, 1);

Color get journeyRingBlue => _journeyColour(journeyBlueArgb, 1);

Color get journeyBloomCream =>
    _journeyColour(journeyCreamArgb, journeyBloomAlpha);

Color get journeyBloomAmber =>
    _journeyColour(journeyAmberArgb, journeyBloomAlpha);

Color get journeyBloomBlue =>
    _journeyColour(journeyBlueArgb, journeyBloomAlpha);

List<Color> journeyRingStrokes(EvaColors colors) => <Color>[
  journeyRingTeal,
  colors.bloom.withValues(alpha: 1),
  journeyRingBlue,
];
