import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/settings_scope.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/ritual_haptic.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/features/reading/domain/reading_focus.dart';
import 'package:evangelion/features/reading/presentation/bloc/reading_cubit.dart';
import 'package:evangelion/features/reading/presentation/reading_l10n.dart';
import 'package:evangelion/features/reading/presentation/widgets/breath_guide_line.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_app_bar.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_pill.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_quiz_cta.dart';
import 'package:evangelion/features/reading/presentation/widgets/stale_reading_chip.dart';
import 'package:evangelion/features/reading/presentation/widgets/verse_line.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class ReadingPage extends StatelessWidget {
  const ReadingPage({super.key, this.cubit});

  final ReadingCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final ReadingCubit? passed = cubit;
    final ReadingCubit resolved = passed ?? getIt<ReadingCubit>();

    return BlocProvider<ReadingCubit>.value(
      value: resolved,
      child: const _ReadingBody(),
    );
  }
}

class _ReadingBody extends StatefulWidget {
  const _ReadingBody();

  @override
  State<_ReadingBody> createState() => _ReadingBodyState();
}

class _ReadingBodyState extends State<_ReadingBody> {
  Locale? _locale;

  final ValueNotifier<ReadingLanguage> _arm = ValueNotifier<ReadingLanguage>(
    ReadingLanguage.english,
  );

  int get _fontStep => fontStepFromScaler(MediaQuery.textScalerOf(context));

  final ValueNotifier<int> _revealed = ValueNotifier<int>(0);

  /// The passage identity the entrance last ran for: reading **and arm**.
  /// Both arms of one reading carry the same `reading_id`, so the id alone
  /// cannot tell a language switch from no change at all — and a switch
  /// that looks like no change keeps the other arm's rows on screen.
  (String, ReadingLanguage)? _entranceFor;

  final ValueNotifier<int?> _hot = ValueNotifier<int?>(null);

  final ValueNotifier<bool> _focusDim = ValueNotifier<bool>(false);

  Timer? _idle;

  Timer? _stagger;

  final ValueNotifier<bool> _bookmarked = ValueNotifier<bool>(false);

  late final Listenable _verseListenable = Listenable.merge(<Listenable>[
    _hot,
    _revealed,
  ]);

  final Map<int, Widget> _verseRows = <int, Widget>{};

  /// What each cached row was built from: revealed, hot, the verse's own
  /// text and the passage's arm. Text and arm belong in the signature
  /// because a row is those things too — omitting them handed back the
  /// previous arm's widget after a language switch.
  final Map<int, (bool, bool, String, ReadingLanguage)> _verseRowSignatures =
      <int, (bool, bool, String, ReadingLanguage)>{};

  RitualSettings? _ritualSettings;

  Duration _focusDelay = const Duration(seconds: 4);

  LumenScene? _scene;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scene = NeuralMotionScope.of(context).lumenScene;
    final Locale locale = Localizations.localeOf(context);
    if (locale != _locale) {
      _locale = locale;
      _load(ReadingLanguage.forLocale(locale.languageCode));
    }
  }

  void _load(ReadingLanguage language) {
    _arm.value = language;
    context.read<ReadingCubit>().load(language);
  }

  void _onLanguageChanged(ReadingLanguage chosen) {
    _load(chosen);
  }

  @override
  void dispose() {
    _idle?.cancel();
    _stagger?.cancel();

    if (_focusDim.value) {
      _scene?.undimFocus();
    }

    _hot.dispose();
    _revealed.dispose();
    _focusDim.dispose();
    _bookmarked.dispose();
    _arm.dispose();
    super.dispose();
  }

  void _runEntrance(ScriptureText passage) {
    _stagger?.cancel();
    final int count = passage.verses.length;
    if (count == 0) return;

    if (MediaQuery.disableAnimationsOf(context)) {
      if (mounted) _revealed.value = count;
      return;
    }
    final List<Duration> schedule = verseEntranceSchedule(
      count: count,
      immediate: false,
    );
    int step = 0;
    void next() {
      if (!mounted || step >= schedule.length) return;
      _stagger = Timer(schedule[step], () {
        step++;
        if (mounted) _revealed.value = step;
        next();
      });
    }

    next();
  }

  void _poke() {
    _idle?.cancel();
    _setFocusDim(false);
    _idle = Timer(_focusDelay, () {
      if (!mounted) return;
      _focusDim.value = true;

      _scene?.dimFocus();
    });
  }

  void _setFocusDim(bool dimmed) {
    if (_focusDim.value == dimmed) return;
    if (mounted) _focusDim.value = dimmed;
    if (dimmed) {
      _scene?.dimFocus();
    } else {
      _scene?.undimFocus();
    }
  }

  void _onFontStepChanged(int step) {
    fireRitualHaptic(
      RitualHaptic.fontStep,
      enabled: _ritualSettings?.haptics ?? true,
    );

    unawaited(SettingsScope.handleOf(context).setFontStep(step));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    final RitualSettings ritual = SettingsScope.ritualOf(context);
    _ritualSettings = ritual;

    _focusDelay = Duration(seconds: ritual.focusDelaySec);

    return Listener(
      onPointerDown: (PointerDownEvent _) => _poke(),
      child: NeuralScaffold(
        padding: EdgeInsets.zero,

        child: BlocBuilder<ReadingCubit, ReadingState>(
          buildWhen: (ReadingState previous, ReadingState current) =>
              previous.status != current.status ||
              previous.scripture != current.scripture ||
              previous.failure != current.failure,
          builder: (BuildContext context, ReadingState state) {
            final ScriptureText? passage = state.scripture;

            final (String, ReadingLanguage)? entranceKey = passage == null
                ? null
                : (passage.readingId, passage.language);
            if (passage != null && _entranceFor != entranceKey) {
              _entranceFor = entranceKey;

              _verseRows.clear();
              _verseRowSignatures.clear();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                _revealed.value = 0;
                _hot.value = null;
                _runEntrance(passage);

                _poke();
              });
            }

            return Column(
              children: <Widget>[
                _bars(context, strings, state),
                Expanded(child: _body(context, strings, state)),

                if (passage != null && passage.questionCount > 0)
                  ReadingQuizCta(
                    caption: strings.quizCaption(passage.questionCount),

                    onPressed: () => unawaited(
                      context.router.pushPath(
                        '${AppRoutes.quiz}?$quizLanguageQuery=${_arm.value.code}',
                      ),
                    ),
                  ),

                ValueListenableBuilder<ReadingLanguage>(
                  valueListenable: _arm,
                  builder:
                      (
                        BuildContext context,
                        ReadingLanguage arm,
                        Widget? child,
                      ) => ReadingPill(
                        fontStep: _fontStep,
                        onFontStepChanged: _onFontStepChanged,
                        language: arm,

                        onLanguageChanged: _onLanguageChanged,
                      ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _bars(
    BuildContext context,
    AppLocalizations strings,
    ReadingState state,
  ) {
    final ScriptureText? passage = state.scripture;

    return ValueListenableBuilder<bool>(
      valueListenable: _focusDim,
      builder: (BuildContext context, bool focusDim, Widget? child) =>
          AnimatedOpacity(
            opacity: focusDim ? chromeDimOpacity : 1,
            duration: focusDimTransition,
            curve: EvaMotion.interactiveCurve,

            child: ValueListenableBuilder<bool>(
              valueListenable: _bookmarked,
              builder: (BuildContext context, bool bookmarked, Widget? child) =>
                  ReadingAppBar(
                    title: passage?.reference ?? '',
                    titleLanguage: passage?.language,
                    meta: strings.crumbMeta(
                      category: passage == null || passage.verses.isEmpty
                          ? '—'
                          : '${passage.verses.first.bookNumber}',
                      verses: passage?.verses.length ?? 0,
                    ),
                    onBack: () => unawaited(context.router.maybePop()),
                    onBookmarkToggled: () {
                      fireRitualHaptic(
                        RitualHaptic.bookmark,
                        enabled: _ritualSettings?.haptics ?? true,
                      );
                      _bookmarked.value = !_bookmarked.value;
                    },
                    bookmarked: bookmarked,
                  ),
            ),
          ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations strings,
    ReadingState state,
  ) => switch (state.status) {
    ReadingStatus.loading => _readingSkeleton(strings),
    ReadingStatus.failed => Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: ErrorView(
          message: state.failure?.message ?? '',

          onRetry: () => context.read<ReadingCubit>().retry(_arm.value),
          retryLabel: strings.readingRetry,

          retryFamily: arabicAwareFamily(
            Directionality.of(context),
            EvaTypography.uiFamily,
          ),
        ),
      ),
    ),
    ReadingStatus.ready => switch (state.scripture) {
      final ScriptureText passage when passage.verses.isEmpty => Center(
        child: EmptyState(
          icon: Icons.menu_book_outlined,
          title: strings.readingEmptyTitle,
          message: strings.readingEmptyMessage,
        ),
      ),
      // A stale passage keeps its notice pinned above the list, outside the
      // scroll: it is a fact about what is on screen, not content to scroll
      // past. The list keeps its own `Expanded`, so the column fits the
      // bounded height `_body` is given.
      final ScriptureText passage => Column(
        children: <Widget>[
          if (passage.isStale)
            StaleReadingChip(label: strings.readingStaleNotice),
          Expanded(child: _verseList(context, strings, passage)),
        ],
      ),

      null => Center(
        child: EmptyState(
          icon: Icons.menu_book_outlined,
          title: strings.readingEmptyTitle,
          message: strings.readingEmptyMessage,
        ),
      ),
    },
  };

  Widget _readingSkeleton(AppLocalizations strings) => EvaSkeleton(
    label: strings.readingLoading,
    child: ListView.separated(
      padding: const EdgeInsets.fromLTRB(26, 14, 26, 12),
      itemCount: _skeletonVerses,
      separatorBuilder: (BuildContext context, int _) =>
          const SizedBox(height: _skeletonVerseGap),
      itemBuilder: (BuildContext context, int _) => const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              EvaBoneLine(
                width: _skeletonNumeralWidth,
                height: _skeletonNumeralHeight,
              ),
              SizedBox(width: _skeletonNumeralGap),
              Expanded(child: EvaBoneLine(height: _skeletonLineHeight)),
            ],
          ),
          SizedBox(height: _skeletonLineGap),
          EvaBoneLine(height: _skeletonLineHeight),
          SizedBox(height: _skeletonLineGap),
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: _skeletonLastLineFactor,
            child: EvaBoneLine(height: _skeletonLineHeight),
          ),
        ],
      ),
    ),
  );

  static const int _skeletonVerses = 3;

  static const double _skeletonLineHeight = 14;

  static const double _skeletonLineGap = 12;

  static const double _skeletonVerseGap = 18;

  static const double _skeletonNumeralWidth = 12;

  static const double _skeletonNumeralHeight = 9;

  static const double _skeletonNumeralGap = 7;

  static const double _skeletonLastLineFactor = 0.62;

  Widget _verseList(
    BuildContext context,
    AppLocalizations strings,
    ScriptureText passage,
  ) {
    return ListenableBuilder(
      listenable: _verseListenable,
      builder: (BuildContext context, Widget? child) {
        final int? anchor = (_ritualSettings?.breathGuide ?? true)
            ? _hot.value
            : null;
        final int anchorIndex = anchor == null
            ? -1
            : passage.verses.indexWhere((Verse v) => v.number == anchor);
        return EvaPullToRefresh(
          // `_arm` and not `passage.language`: the gesture refreshes **the arm
          // the dial is on**, which is the same thing `retry` does. They are
          // almost always equal, and they are not equal during a switch — the
          // old passage is still on screen while the new arm loads, and
          // refreshing the old one would repaint the arm the reader left.
          onRefresh: () => context.read<ReadingCubit>().refresh(_arm.value),
          semanticsLabel: strings.readingPullToRefresh,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(26, 14, 26, 12),

            // **AlwaysScrollable, parented by Bouncing.** A reading shorter than
            // the viewport is common — a three-verse passage on a tall phone —
            // and under the default physics that list is not draggable at all,
            // so the gesture would be unreachable exactly where it is most
            // useful. Bouncing is what lets `pixels` go below `minScrollExtent`,
            // which is what the indicator reads.
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),

            itemCount: passage.verses.length + (anchorIndex >= 0 ? 1 : 0),
            itemBuilder: (BuildContext context, int index) {
              if (anchorIndex >= 0 && index == anchorIndex + 1) {
                return const BreathGuideLine();
              }
              final int verseIndex = anchorIndex >= 0 && index > anchorIndex
                  ? index - 1
                  : index;
              final Verse verse = passage.verses[verseIndex];

              // **Verse index, not list index.** The breath-guide line inserts
              // an item after the chosen verse, shifting every later row's
              // list index by one. Keying `revealed` off the list index pushed
              // the last verse's index onto `_revealed == verses.length`,
              // flipping it to unrevealed — invisible, yet still tappable
              // through the row's opaque detector.
              final bool revealed = verseIndex < _revealed.value;
              final bool hot = _hot.value == verse.number;
              final (bool, bool, String, ReadingLanguage) signature = (
                revealed,
                hot,
                verse.text,
                passage.language,
              );
              if (_verseRowSignatures[verse.number] != signature) {
                _verseRowSignatures[verse.number] = signature;
                _verseRows[verse.number] = _verseRow(
                  context: context,
                  verse: verse,
                  key: ValueKey<int>(verse.number),
                  revealed: revealed,
                  hot: hot,
                  language: passage.language,
                );
              }

              return _verseRows[verse.number]!;
            },
          ),
        );
      },
    );
  }

  Widget _verseRow({
    required BuildContext context,
    required Verse verse,
    required Key key,
    required bool revealed,
    required bool hot,
    required ReadingLanguage language,
  }) {
    return GestureDetector(
      onTap: () => _hot.value = verse.number,
      behavior: HitTestBehavior.opaque,
      child: VerseLine(
        key: key,
        number: verse.number,
        language: language,

        text: verse.text,
        paint: versePaintFor(
          visibility: revealed
              ? VerseVisibility.inView
              : VerseVisibility.outOfView,
          hot: hot,
          entranceComplete: revealed,
        ),
      ),
    );
  }
}

const Duration focusIdleDelay = Duration(seconds: 4);

const double chromeDimOpacity = 0.2;

const Duration focusDimTransition = Duration(milliseconds: 900);
