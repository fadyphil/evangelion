import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class ServantOutcomeBanner extends StatelessWidget {
  const ServantOutcomeBanner({required this.message, super.key});

  final String message;

  static const double checkSize = 20;

  static const double checkGap = EvaSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: EvaSpacing.md),
        child: EvaAnimate(
          trigger: message,
          effects: MotionMoment.routine.entrance(const Offset(0, 0.05)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  Icons.check_circle_outline,
                  size: checkSize,
                  color: colors.okInk,
                ),
              ),
              const SizedBox(width: checkGap),
              Expanded(
                child: Text(
                  message,
                  style: arabicAware(
                    Theme.of(context).textTheme.bodyMedium!,
                    direction,
                  ).copyWith(color: colors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
