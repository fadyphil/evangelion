library;

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/core/common/app_config.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class WorkshopAppBar extends StatelessWidget {
  const WorkshopAppBar({super.key});

  static const EdgeInsets padding = EdgeInsets.fromLTRB(18, 46, 18, 4);

  static const double minHeight = 34;

  static const double gap = 10;

  static const double titleWidthFactor = 0.52;

  static const double titleSize = 15;

  static const double titleTracking = -0.01;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final TextDirection direction = Directionality.of(context);

    return Padding(
      padding: WorkshopAppBar.padding,
      child: Stack(
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: WorkshopAppBar.minHeight,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              spacing: WorkshopAppBar.gap,
              children: <Widget>[
                IconActionButton(
                  icon: Icons.arrow_back_ios_new,

                  iconSize: 16,
                  tooltip: strings.settingsBack,

                  tooltipFamily: arabicAwareFamily(
                    direction,
                    EvaTypography.uiFamily,
                  ),

                  onPressed: () => unawaited(context.router.maybePop()),
                ),
                const _VersionChip(),
              ],
            ),
          ),

          Positioned.fill(
            child: Center(
              child: FractionallySizedBox(
                widthFactor: WorkshopAppBar.titleWidthFactor,
                child: Text(
                  strings.settingsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: arabicAware(
                    Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontSize: WorkshopAppBar.titleSize,
                      fontWeight: FontWeight.w600,
                      letterSpacing:
                          WorkshopAppBar.titleSize *
                          WorkshopAppBar.titleTracking,
                      color: context.colors.ink,
                    ),
                    direction,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionChip extends StatelessWidget {
  const _VersionChip();

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Semantics(
      label: context.l10n.settingsVersion,
      excludeSemantics: true,
      child: Text(
        AppConfig.appVersion,
        style: arabicAware(
          EvaTypography.monoCaps(colors).copyWith(
            fontSize: EvaSectionHeader.sectionSize,

            letterSpacing: direction == TextDirection.rtl
                ? 0
                : EvaSectionHeader.sectionSize *
                      EvaSectionHeader.sectionTracking,

            color: colors.ink2,
          ),
          direction,
        ),
      ),
    );
  }
}
