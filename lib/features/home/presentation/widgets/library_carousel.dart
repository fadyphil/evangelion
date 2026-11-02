import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/home/presentation/home_l10n.dart';
import 'package:evangelion/features/home/presentation/widgets/card_washes.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/material.dart';

class LibraryCarousel extends StatelessWidget {
  const LibraryCarousel({
    required this.status,
    required this.books,
    required this.loadingLabel,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.unavailableReason,
    required this.failureMessage,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  /// Where the catalogue read is in its own lifecycle.
  ///
  /// The list is non-null on the cubit's success arm, so `books.isEmpty` is an
  /// **answer** and not a wait — but while the request is open the list is also
  /// empty, and the strip rendered that as the header's `0 scrolls` over a blank
  /// band. The status is what tells "nothing yet" from "nothing at all".
  final HomeSectionStatus status;

  final List<LibraryBook> books;

  /// What a screen reader is told while the strip is a skeleton.
  final String loadingLabel;

  /// The empty state, shown when the catalogue answered with no books.
  final String emptyTitle;

  final String emptyMessage;

  final String unavailableReason;

  final String? failureMessage;

  final String retryLabel;

  final VoidCallback? onRetry;

  static const double labelInset = 18;

  static const double labelGap = 20;

  static const double labelBottomGap = 10;

  static const double cardGap = 12;

  static const double stripGutter = 14;

  static const double labelSeparation = 8;

  static const double cardWidth = 168;

  static const double cardHeight = 132;

  static const double cardRadius = 20;

  static const EdgeInsets cardPadding = EdgeInsets.all(EvaSpacing.lg);

  static const double titleSize = 19;

  static const double titleSizeArabic = 17;

  static const double captionSize = 9;

  static const double captionSizeArabic = 10;

  static const double captionTracking = 0.16;

  static const double sealInset = 12;

  static const EdgeInsets sealPadding = EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 3,
  );

  static const double sealSize = 8.5;

  static const double sealTracking = 0.14;

  static const double sealedWashFactor = 0.35;

  static const double sealedCardOpacity = 0.8;

  /// How many card bones the loading strip draws.
  ///
  /// Three, because the real catalogue is unknown at that moment and three is the
  /// count that reads as *"a strip of cards"* without claiming how many the cohort
  /// has. It is also the number of cards a phone shows edge-to-edge, so the strip
  /// does not look emptier than it will be.
  static const int skeletonCards = 3;

  static String captionFor(AppLocalizations strings, LibraryBook book) {
    final String category = book.category.label(strings);
    final int? count = book.verseCount;
    return count == null
        ? category
        : '$category · ${strings.verseCount(count)}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    final String? failure = failureMessage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            labelInset,
            labelGap,
            labelInset,
            labelBottomGap,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  monoCapsText(strings.homeTheLibrary, direction),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _monoStyle(colors, direction),
                ),
              ),

              const SizedBox(width: labelSeparation),
              // **Held back until the catalogue has answered.** `0 scrolls · 0
              // open` is a claim about the cohort's shelf, and during the wait
              // there is no shelf to count — that sentence over a blank strip was
              // this section's whole loading state. The label on the left stays:
              // it names the section rather than counting it.
              if (status == HomeSectionStatus.ready)
                Flexible(
                  child: Text(
                    monoCapsText(
                      strings.scrollsOpen(
                        scrolls: books.length,
                        open: _openCount,
                      ),
                      direction,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    textAlign: direction == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.left,
                    style: _monoStyle(colors, direction),
                  ),
                ),
            ],
          ),
        ),
        if (failure case final String message)
          ErrorView(
            message: message,
            retryLabel: retryLabel,
            retryFamily: strings.retryLabelFamily,
            onRetry: onRetry,
          )
        else if (status == HomeSectionStatus.loading)
          // **The strip's own geometry, with the cards missing.** The bones are
          // [cardWidth] × [cardHeight] with [cardRadius] — the card's numbers, not
          // estimates — so the strip does not resize when the catalogue lands.
          SizedBox(
            height: cardHeight,
            child: EvaSkeleton(
              label: loadingLabel,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: LibraryCarousel.stripGutter,
                ),
                itemCount: skeletonCards,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: cardGap),
                itemBuilder: (BuildContext context, int index) =>
                    const EvaBoneBlock(
                      width: cardWidth,
                      height: cardHeight,
                      radius: cardRadius,
                    ),
              ),
            ),
          )
        else if (books.isEmpty)
          // **An answered shelf with nothing on it.** Compact rather than the
          // screen-scale [EmptyState], because this is one band of `/` and not a
          // page: the section keeps its heading, its place in the scroll and its
          // height, and says why the strip is not there.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: LibraryCarousel.stripGutter,
            ),
            child: StateView(
              compact: true,
              tone: StateViewTone.quiet,
              icon: Icons.menu_book_outlined,
              title: emptyTitle,
              message: emptyMessage,
            ),
          )
        else
          SizedBox(
            height: cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,

              padding: const EdgeInsets.symmetric(
                horizontal: LibraryCarousel.stripGutter,
              ),
              itemCount: books.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: cardGap),
              itemBuilder: (BuildContext context, int index) => _BookCard(
                book: books[index],
                strings: strings,
                unavailableReason: unavailableReason,
              ),
            ),
          ),
      ],
    );
  }

  TextStyle _monoStyle(EvaColors colors, TextDirection direction) =>
      arabicAware(
        EvaTypography.monoCaps(colors).copyWith(color: colors.ink2),
        direction,
      ).copyWith(
        letterSpacing: direction == TextDirection.rtl ? 0 : captionTracking,
      );

  int get _openCount => books.where((LibraryBook b) => !b.sealed).length;
}

class _BookCard extends StatelessWidget {
  const _BookCard({
    required this.book,
    required this.strings,
    required this.unavailableReason,
  });

  final LibraryBook book;
  final AppLocalizations strings;
  final String unavailableReason;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Semantics(
      button: true,
      enabled: false,

      label:
          '${book.nameFor(direction)} · '
          '${LibraryCarousel.captionFor(strings, book)} — '
          '$unavailableReason',
      excludeSemantics: true,
      child: SizedBox(
        width: LibraryCarousel.cardWidth,
        child: GlassSurface(
          radius: LibraryCarousel.cardRadius,
          padding: LibraryCarousel.cardPadding,

          seam: false,
          bloomColor: homeCardWash(book.bloomArgb).withValues(
            alpha: book.sealed ? LibraryCarousel.sealedWashFactor : 1.0,
          ),
          child: Stack(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    book.nameFor(direction),

                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: arabicAware(
                      EvaTypography.textTheme(colors).headlineSmall!.copyWith(
                        fontFamily: EvaTypography.scriptureFamily,
                        fontSize: direction == TextDirection.rtl
                            ? LibraryCarousel.titleSizeArabic
                            : LibraryCarousel.titleSize,
                        fontWeight: FontWeight.w600,
                        color: book.sealed ? colors.ink2 : colors.ink,
                      ),
                      direction,
                    ),
                  ),
                  Text(
                    monoCapsText(
                      LibraryCarousel.captionFor(strings, book),
                      direction,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: arabicAware(
                      EvaTypography.monoCaps(colors).copyWith(
                        fontSize: direction == TextDirection.rtl
                            ? LibraryCarousel.captionSizeArabic
                            : LibraryCarousel.captionSize,
                        letterSpacing: direction == TextDirection.rtl
                            ? 0
                            : LibraryCarousel.captionTracking,
                        color: colors.ink2,
                      ),
                      direction,
                    ),
                  ),
                ],
              ),
              if (book.sealed)
                Positioned(
                  top: LibraryCarousel.sealInset,
                  right: LibraryCarousel.sealInset,
                  child: _SealBadge(label: strings.homeSealed),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SealBadge extends StatelessWidget {
  const _SealBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Container(
      padding: LibraryCarousel.sealPadding,
      decoration: BoxDecoration(
        color: colors.canvas.withValues(alpha: 0.25),
        borderRadius: const BorderRadius.all(Radius.circular(EvaRadii.chip)),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Text(
        monoCapsText(label, direction),
        style: arabicAware(
          EvaTypography.monoCaps(colors).copyWith(
            fontSize: LibraryCarousel.sealSize,
            letterSpacing: direction == TextDirection.rtl
                ? 0
                : LibraryCarousel.sealTracking,
            color: colors.ink2,
          ),
          direction,
        ),
      ),
    );
  }
}
