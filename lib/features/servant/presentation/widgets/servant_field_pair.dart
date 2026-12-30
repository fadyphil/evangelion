import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class ServantFieldPair extends StatelessWidget {
  const ServantFieldPair({
    required this.first,
    required this.second,
    super.key,
  });

  final Widget first;

  final Widget second;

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
