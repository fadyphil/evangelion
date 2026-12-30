import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

enum ServantHubCardStyle { hero, duty, exit }

class ServantHubCard extends StatelessWidget {
  const ServantHubCard({
    required this.style,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final ServantHubCardStyle style;

  final String title;

  final String description;

  final IconData icon;

  final VoidCallback onTap;

  static const double heroRadius = EvaRadii.heroPanel;

  static const double heroPadding = EvaSpacing.lg;

  static const double dutyPadding = EvaSpacing.md;

  static const double heroMarkBox = 46;

  static const double heroMarkSize = 22;

  static const double dutyMarkSize = 20;

  static const double heroFillAlpha = 0.06;

  static const double heroBorderAlpha = 0.5;

  static const double heroMarkBorderAlpha = 0.42;

  static const double heroGap = EvaSpacing.md;

  static const double dutyGap = EvaSpacing.sm;

  static const double dutyDescriptionGap = EvaSpacing.sm;

  static const double exitGap = EvaSpacing.md;

  static const double exitChevronGap = EvaSpacing.sm;

  static const double exitGlyphOffset = 2;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return switch (style) {
      ServantHubCardStyle.hero => _hero(context, colors, direction),
      ServantHubCardStyle.duty => _duty(context, colors, direction),
      ServantHubCardStyle.exit => _exit(context, colors, direction),
    };
  }

  Widget _hero(
    BuildContext context,
    EvaColors colors,
    TextDirection direction,
  ) => GlassSurface(
    radius: heroRadius,
    padding: const EdgeInsets.all(heroPadding),

    fill: colors.ember.withValues(alpha: heroFillAlpha),
    borderColor: colors.ember.withValues(alpha: heroBorderAlpha),
    onTap: onTap,

    semanticLabel: '',
    child: Row(
      children: <Widget>[
        _Mark(
          icon: icon,
          box: heroMarkBox,
          glyphSize: heroMarkSize,
          radius: EvaRadii.button,

          ink: colors.emberInk,
          rim: colors.ember.withValues(alpha: heroMarkBorderAlpha),
        ),
        const SizedBox(width: heroGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,

                style: arabicAware(
                  Theme.of(context).textTheme.headlineSmall!.copyWith(
                    fontFamily: EvaTypography.scriptureFamily,
                    fontWeight: FontWeight.w500,
                    color: colors.ink,
                  ),
                  direction,
                ),
              ),
              const SizedBox(height: EvaSpacing.xs),
              Text(
                description,
                style: arabicAware(
                  Theme.of(context).textTheme.bodyMedium!,
                  direction,
                ).copyWith(color: colors.ink2),
              ),
            ],
          ),
        ),
        const SizedBox(width: EvaSpacing.sm),

        _Chevron(color: colors.emberInk),
      ],
    ),
  );

  Widget _duty(
    BuildContext context,
    EvaColors colors,
    TextDirection direction,
  ) => GlassSurface(
    padding: const EdgeInsets.all(dutyPadding),
    onTap: onTap,
    semanticLabel: '',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: dutyMarkSize, color: colors.ink2),
            const SizedBox(width: dutyGap),
            Expanded(
              child: Text(
                title,
                style: arabicAware(
                  Theme.of(context).textTheme.titleSmall!
                      .copyWith(fontWeight: FontWeight.w600, color: colors.ink),
                  direction,
                ),
              ),
            ),
            const SizedBox(width: EvaSpacing.sm),
            _Chevron(color: colors.ink2),
          ],
        ),
        const SizedBox(height: dutyDescriptionGap),

        Text(
          description,
          style: arabicAware(
            Theme.of(context).textTheme.bodySmall!,
            direction,
          ).copyWith(color: colors.ink2),
        ),
      ],
    ),
  );

  Widget _exit(
    BuildContext context,
    EvaColors colors,
    TextDirection direction,
  ) => Semantics(
    button: true,

    label: '',
    child: EvaFocusRing(
      radius: 0,
      child: EvaInk(
        onPressed: onTap,
        borderRadius: BorderRadius.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: EvaSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, size: dutyMarkSize, color: colors.ink2),
              const SizedBox(width: exitGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: arabicAware(
                        Theme.of(context).textTheme.bodyMedium!
                            .copyWith(color: colors.ink2),
                        direction,
                      ),
                    ),
                    const SizedBox(height: EvaSpacing.xs),
                    Text(
                      description,
                      style: arabicAware(
                        Theme.of(context).textTheme.bodySmall!,
                        direction,
                      ).copyWith(color: colors.ink2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: exitChevronGap),

              Padding(
                padding: const EdgeInsets.only(top: exitGlyphOffset),
                child: _Chevron(color: colors.ink2),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Mark extends StatelessWidget {
  const _Mark({
    required this.icon,
    required this.box,
    required this.glyphSize,
    required this.radius,
    required this.ink,
    required this.rim,
  });

  final IconData icon;

  final double box;

  final double glyphSize;

  final double radius;

  final Color ink;

  final Color rim;

  @override
  Widget build(BuildContext context) => Container(
    width: box,
    height: box,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: rim),
    ),
    alignment: Alignment.center,
    child: Icon(icon, size: glyphSize, color: ink),
  );
}

class _Chevron extends StatelessWidget {
  const _Chevron({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Icon(
      rtl ? Icons.chevron_left : Icons.chevron_right,
      size: EvaSpacing.lg,
      color: color,
    );
  }
}
