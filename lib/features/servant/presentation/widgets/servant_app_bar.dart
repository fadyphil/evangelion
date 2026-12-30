import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class ServantAppBar extends StatelessWidget {
  const ServantAppBar({required this.title, super.key});

  final String title;

  static const double horizontalInset = EvaSpacing.lg;

  static const double topInset = 8;

  static const double bottomInset = 4;

  static const EdgeInsets padding = EdgeInsets.fromLTRB(
    horizontalInset,
    topInset,
    horizontalInset,
    bottomInset,
  );

  static const double minHeight = 44;

  static const double height = topInset + minHeight + bottomInset;

  static const double titleSize = 15;

  static const double controlZone = 44 + 8;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: ServantAppBar.padding,
        child: SizedBox(
          height: minHeight,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double maxTitle = constraints.maxWidth - 2 * controlZone;
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned.fill(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: maxTitle > 0 ? maxTitle : 0,
                        ),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: arabicAware(
                            Theme.of(context).textTheme.titleMedium!.copyWith(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w600,
                              color: colors.ink,
                            ),
                            direction,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      IconActionButton(
                        icon: Icons.arrow_back_ios_new,

                        iconSize: 16,

                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,

                        tooltipFamily: arabicAwareFamily(
                          direction,
                          EvaTypography.uiFamily,
                        ),

                        onPressed: () => unawaited(context.router.maybePop()),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
