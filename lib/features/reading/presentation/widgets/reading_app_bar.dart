import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ReadingAppBar extends StatelessWidget {
  const ReadingAppBar({
    required this.title,
    required this.meta,
    this.onBack,
    this.onBookmarkToggled,
    this.bookmarked = false,
    this.titleLanguage,
    super.key,
  });

  final String title;

  /// The arm [title] is written in, when the caller knows it. The title is
  /// the passage's own reference, so it follows the passage's arm — not the
  /// app locale the meta line below it still belongs to. `null` keeps the
  /// ambient direction.
  final ReadingLanguage? titleLanguage;

  final String meta;

  final VoidCallback? onBack;

  final VoidCallback? onBookmarkToggled;

  final bool bookmarked;

  static const EdgeInsets titlePadding = EdgeInsets.fromLTRB(18, 46, 18, 4);

  static const EdgeInsets metaPadding = EdgeInsets.fromLTRB(18, 0, 18, 4);

  static const double rowGap = 10;

  static const double rowMinHeight = 34;

  static const double titleSize = 15;

  static const FontWeight titleWeight = FontWeight.w600;

  static const double titleTracking = -0.15;

  static const double titleMaxWidthFraction = 0.52;

  static const double metaSize = 9.5;

  static const double metaTracking = 1.33;

  static const double chevronSize = 16;

  static const EdgeInsets chevronPadding = EdgeInsets.symmetric(
    horizontal: 6,
    vertical: 4,
  );

  static const double pressedScale = 0.9;

  static const double bookmarkSize = 30;

  static const double bookmarkRadius = 99;

  static const double bookmarkBorderWidth = 1;

  static const double bookmarkGlyphSize = 12;

  static const double bookmarkGlowBlur = 12;

  static const double bookmarkGlowAlpha = 0.35;

  static const double bookmarkLitBorderAlpha = 0.6;

  static const double bookmarkHoverBorderAlpha = 0.5;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: titlePadding,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: rowMinHeight),

            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                _Title(text: title, language: titleLanguage),
                Row(
                  children: <Widget>[
                    _IconHit(
                      onPressed: onBack,
                      semanticLabel: context.l10n.readingBack,
                      child: Padding(
                        padding: chevronPadding,
                        child: Text(
                          '‹',
                          style: EvaTypography.textTheme(colors).bodyLarge!
                              .copyWith(
                                fontFamily: EvaTypography.uiFamily,
                                fontSize: chevronSize,
                                color: colors.ink2,
                              ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    _IconHit(
                      onPressed: onBookmarkToggled,
                      semanticLabel: context.l10n.readingBookmark,
                      child: SizedBox.square(
                        dimension: bookmarkSize,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: bookmarked
                                  ? colors.ember.withValues(
                                      alpha: bookmarkLitBorderAlpha,
                                    )
                                  : colors.glassBorder,
                            ),

                            boxShadow: bookmarked
                                ? <BoxShadow>[
                                    BoxShadow(
                                      color: colors.ember.withValues(
                                        alpha: bookmarkGlowAlpha,
                                      ),
                                      blurRadius: bookmarkGlowBlur,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: FourPointedStar(
                              size: bookmarkGlyphSize,
                              color: bookmarked ? colors.ember : colors.ink2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: metaPadding,
          child: Text(
            meta,

            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,

            style: arabicAware(
              EvaTypography.monoCaps(colors).copyWith(
                fontSize: metaSize,
                letterSpacing: metaTracking,
                color: colors.ink2,
              ),
              Directionality.of(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.text, this.language});

  final String text;

  final ReadingLanguage? language;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = switch (language) {
      ReadingLanguage.arabic => TextDirection.rtl,
      ReadingLanguage.english => TextDirection.ltr,
      null => Directionality.of(context),
    };
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            ReadingAppBar.titleMaxWidthFraction *
            MediaQuery.sizeOf(context).width,
      ),
      child: Text(
        text,

        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        textDirection: direction,

        style: arabicAware(
          EvaTypography.textTheme(colors).bodyLarge!.copyWith(
            fontFamily: EvaTypography.uiFamily,
            fontSize: ReadingAppBar.titleSize,
            fontWeight: ReadingAppBar.titleWeight,
            letterSpacing: ReadingAppBar.titleTracking,
            color: colors.ink,
          ),
          direction,
        ),
      ),
    );
  }
}

class _IconHit extends StatelessWidget {
  const _IconHit({
    required this.child,
    required this.semanticLabel,
    required this.onPressed,
  });

  final Widget child;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    button: true,
    enabled: onPressed != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: child,
    ),
  );
}
