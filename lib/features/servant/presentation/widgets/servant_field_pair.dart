import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/material.dart';

/// Two short fields that become one row when there is room for both.
///
/// The schedule form's chapter-and-verse boundaries and the editor's
/// points-and-order pair are four- and five-character answers stacked as
/// full-width rows, which reads as six empty lines on a wide portal column.
/// A boundary is **one fact in two halves**, and this pair lays it out that
/// way once [pairMinWidth] is available and stacks below it — so a 320px
/// phone keeps the shape every screen shipped with and a desktop gets a form
/// half as long.
///
/// Below the threshold the pair is a plain [Column], not a wrap: the halves
/// are two, always two, and a wrap with two children is a column with
/// different code.
class ServantFieldPair extends StatelessWidget {
  const ServantFieldPair({
    required this.first,
    required this.second,
    super.key,
  });

  final Widget first;

  final Widget second;

  /// The width at which the two halves stop stacking.
  ///
  /// Content-driven rather than a device class: at 480 each half is 234 wide
  /// (one [pairGap] between them), which is past the longest label the two
  /// screens use at [kEvaRequiredTextScale] — measured against the Arabic
  /// arm, whose labels run longer than the English ones.
  static const double pairMinWidth = 480;

  static const double pairGap = EvaSpacing.md;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool sideBySide =
          constraints.hasBoundedWidth && constraints.maxWidth >= pairMinWidth;

      if (!sideBySide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            first,
            const SizedBox(height: pairGap),
            second,
          ],
        );
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: first),
          const SizedBox(width: pairGap),
          Expanded(child: second),
        ],
      );
    },
  );
}
