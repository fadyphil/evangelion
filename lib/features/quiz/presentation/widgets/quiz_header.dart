import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class QuizHeader extends StatelessWidget {
  const QuizHeader({
    required this.crumb,
    required this.score,
    required this.total,
    required this.completed,
    required this.current,
    required this.language,
    required this.strings,
    this.onExit,
    super.key,
  });

  final String crumb;

  final int score;

  final int total;

  final int completed;

  final int current;

  final ReadingLanguage language;

  final AppLocalizations strings;

  final VoidCallback? onExit;

  static const EdgeInsets appbarPadding = EdgeInsets.fromLTRB(18, 46, 18, 4);

  static const double crumbMaxWidthFactor = 0.52;

  static const double rowMinHeight = 34;

  static const String chevGlyph = '‹';

  static const double chevFontSize = 16;

  static const double chevTapSize = 44;

  static const double scoreStarSize = 10.5;

  static const double scoreStarGap = 4;

  static const double scoreFontSize = 10.5;

  static const double scoreLetterSpacing = 0.16 * scoreFontSize;

  static const EdgeInsets dotsPadding = EdgeInsets.fromLTRB(0, 8, 0, 4);

  static TextStyle scoreStyleFor(
    BuildContext context,
    ReadingLanguage language,
  ) => Theme.of(context).textTheme.labelMedium!.copyWith(
    fontSize: scoreFontSize,
    letterSpacing: scoreLetterSpacing,
    fontFamily: switch (language) {
      ReadingLanguage.english => EvaTypography.monoFamily,
      ReadingLanguage.arabic => EvaTypography.arabicFamily,
    },
    color: context.colors.emberInk,
  );

  static TextStyle crumbStyleFor(
    BuildContext context,
    ReadingLanguage language,
  ) {
    final TextStyle base = Theme.of(context).textTheme.titleMedium!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.01 * 15,
      color: context.colors.ink,

      overflow: TextOverflow.ellipsis,
    );
    return base.copyWith(
      fontFamily: switch (language) {
        ReadingLanguage.english => EvaTypography.uiFamily,
        ReadingLanguage.arabic => EvaTypography.arabicFamily,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextDirection direction = Directionality.of(context);

    final Widget back = Semantics(
      button: true,
      enabled: onExit != null,
      label: strings.quizExit,

      onTap: onExit,
      excludeSemantics: true,
      child: EvaFocusRing(
        enabled: onExit != null,
        child: EvaInk(
          onPressed: onExit,
          child: SizedBox(
            width: chevTapSize,
            height: chevTapSize,
            child: Center(
              child: Text(
                chevGlyph,
                textDirection: direction,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontSize: chevFontSize,
                  color: context.colors.ink2,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final Widget scoreRow = Semantics(
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FourPointedStar(size: scoreStarSize, color: context.colors.emberInk),
          const SizedBox(width: scoreStarGap),
          Text(strings.digits(score), style: scoreStyleFor(context, language)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: appbarPadding,
          child: SizedBox(
            height: chevTapSize,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) =>
                  Stack(
                    alignment: AlignmentDirectional.center,
                    children: <Widget>[
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: back,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: scoreRow,
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth * crumbMaxWidthFactor,
                        ),
                        child: Text(
                          crumb,
                          maxLines: 1,
                          style: crumbStyleFor(context, language),
                        ),
                      ),
                    ],
                  ),
            ),
          ),
        ),

        Padding(
          padding: dotsPadding,
          child: Center(
            child: ProgressBeads(
              total: total,
              completed: completed,
              current: current,

              semanticLabel: strings.quizProgress,
            ),
          ),
        ),
      ],
    );
  }
}
