import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    this.onRetry,
    this.retryLabel,
    this.retryFamily,
    super.key,
  });

  final String message;

  final VoidCallback? onRetry;

  final String? retryLabel;

  final String? retryFamily;

  static const double iconBox = EvaSpacing.huge * 2;

  static const double iconSize = EvaSpacing.xxxl + EvaSpacing.md;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    assert(
      onRetry == null || retryLabel != null,
      'an ErrorView with a retry action needs a retryLabel — an unlabelled '
      'button is the §14 gap this widget exists to close',
    );

    assert(
      onRetry == null || retryFamily != null,
      'an ErrorView with a retry action needs a retryFamily — `EvaButton'
      '.labelFamily` is required, and the label it renders is localized',
    );

    return Semantics(
      liveRegion: true,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.restart_alt_outlined,
                size: iconSize,
                color: colors.err,
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: arabicAware(
                  Theme.of(context).textTheme.titleMedium!,
                  Directionality.of(context),
                ).copyWith(color: colors.ink),
              ),
              if (onRetry case final VoidCallback retry) ...<Widget>[
                const SizedBox(height: EvaSpacing.xl),
                EvaButton(
                  label: retryLabel ?? 'Retry',

                  labelFamily: retryFamily ?? EvaTypography.uiFamily,
                  onPressed: retry,
                  expanded: false,
                  variant: EvaButtonVariant.secondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
