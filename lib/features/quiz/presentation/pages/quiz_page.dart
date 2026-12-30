import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/app/settings_handle.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/quiz_session.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/ritual_haptic.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/features/quiz/domain/answer_haptic.dart';
import 'package:evangelion/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:evangelion/features/quiz/presentation/quiz_l10n.dart';
import 'package:evangelion/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:evangelion/features/quiz/presentation/widgets/quiz_option_card.dart';
import 'package:evangelion/features/quiz/presentation/widgets/result_sheet.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class QuizPage extends StatelessWidget {
  const QuizPage({super.key, this.bloc});

  final QuizBloc? bloc;

  static const double promptFontSize = 25;

  static const double promptLineHeight = 1.4;

  static const FontWeight promptWeight = FontWeight.w500;

  static const double promptBottomGap = 30;

  static const double promptChEmFactor = 0.5;

  static double get promptMaxWidth =>
      promptMaxChars * promptFontSize * promptChEmFactor;

  static const double promptMaxChars = 26;

  static const double optionGap = EvaSpacing.md;

  static const double bodySidePadding = 26;

  static const EdgeInsets ctaMargin = EdgeInsets.fromLTRB(26, 6, 26, 30);

  static const EdgeInsets ctaPadding = EdgeInsets.symmetric(vertical: 14);

  static const double ctaFontSize = 11;

  static const double ctaLetterSpacing = 0.18 * ctaFontSize;

  static const double ctaBorderAlpha = 0.55;

  static const double ctaHoverFillAlpha = 0.12;

  static const double ctaRadius = 999;

  static const double ctaStarSize = ctaFontSize;
  static const double ctaStarGap = 4;

  static const double ctaDisabledOpacity = 0.45;

  static const double ctaPressedScale = 0.98;

  static TextStyle promptStyleFor(
    BuildContext context,
    ReadingLanguage language,
  ) => Theme.of(context).textTheme.headlineMedium!.copyWith(
    fontSize: promptFontSize,
    height: promptLineHeight,
    fontWeight: promptWeight,
    fontFamily: switch (language) {
      ReadingLanguage.english => EvaTypography.scriptureFamily,
      ReadingLanguage.arabic => EvaTypography.arabicFamily,
    },
    color: context.colors.ink,
  );

  @override
  Widget build(BuildContext context) {
    final QuizBloc? passed = bloc;
    final QuizBloc resolved = passed ?? getIt<QuizBloc>();

    return BlocProvider<QuizBloc>.value(
      value: resolved,
      child: _QuizBody(onExit: () => unawaited(context.router.maybePop())),
    );
  }

  static QuizOptionState optionStateFor(QuizAnswer? answer, String letter) {
    final QuizAnswer? current = answer;
    if (current == null) return QuizOptionState.idle;

    if (!current.isChecked) {
      return current.selectedLetter == letter
          ? QuizOptionState.selected
          : QuizOptionState.idle;
    }

    if (current.selectedLetter != letter) return QuizOptionState.idle;
    return current.isCorrect == true
        ? QuizOptionState.correct
        : QuizOptionState.incorrect;
  }

  static String? verdictSuffixFor(
    AppLocalizations strings,
    QuizAnswer? answer,
    String letter,
  ) {
    final QuizAnswer? current = answer;
    if (current == null) return null;

    if (current.isChecked) {
      return switch (optionStateFor(current, letter)) {
        QuizOptionState.correct => strings.quizCorrectSuffix,
        QuizOptionState.incorrect => strings.quizIncorrectSuffix,
        QuizOptionState.idle || QuizOptionState.selected => null,
      };
    }
    if (current.question.alreadyAnswered) {
      return strings.quizAlreadyAnsweredSuffix;
    }
    return null;
  }
}

class _QuizBody extends StatefulWidget {
  const _QuizBody({required this.onExit});

  final VoidCallback onExit;

  @override
  State<_QuizBody> createState() => _QuizBodyState();
}

class _QuizBodyState extends State<_QuizBody> {
  ReadingLanguage? _handoff;

  ReadingLanguage get _language =>
      _handoff ??
      ReadingLanguage.forLocale(Localizations.localeOf(context).languageCode);

  ReadingLanguage? _requested;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _handoff = _handoffFromRoute(context);
    if (_requested != _language) _load();
  }

  static ReadingLanguage? _handoffFromRoute(BuildContext context) {
    final String? code = context
        .findAncestorWidgetOfExactType<RouteDataScope>()
        ?.routeData
        .queryParams
        .optString(quizLanguageQuery);
    return code == null ? null : ReadingLanguage.fromCode(code);
  }

  void _load() {
    final ReadingLanguage language = _language;
    _requested = language;
    context.read<QuizBloc>().add(QuizStarted(language));
  }

  /// Pull-to-refresh: asks the bloc for a new set of questions and completes
  /// when the round trip does.
  ///
  /// ## WHY IT WAITS FOR THE STATE AND NOT FOR THE EVENT
  ///
  /// `Bloc.add` is fire-and-forget, so the indicator would stop on the next
  /// frame — before a single question arrived — and the reader would be left
  /// looking at the old question with no sign that anything was happening. The
  /// future therefore resolves on the **state**, and it is subscribed
  /// **before** the event is added: a broadcast stream drops what it emits
  /// before a listener attaches, and a refresh that completed in the same
  /// microtask would hang the indicator forever.
  ///
  /// The status is also checked first, because it is the same condition
  /// `_onRefreshed` uses to refuse: if the bloc would ignore the event, no
  /// state would ever arrive and the returned future would never complete.
  Future<void> _refresh(BuildContext context) {
    final QuizBloc bloc = context.read<QuizBloc>();
    if (bloc.state.status != QuizStatus.ready || bloc.state.isRefreshing) {
      return Future<void>.value();
    }

    final Future<QuizState> settled = bloc.stream.firstWhere(
      (QuizState next) => !next.isRefreshing,
    );
    bloc.add(QuizRefreshed(_language));
    return settled;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    return BlocListener<QuizBloc, QuizState>(
      listenWhen: _gradedJustNow,
      listener: _onGraded,
      child: BlocBuilder<QuizBloc, QuizState>(
        builder: (BuildContext context, QuizState state) =>
            _body(context, strings: strings, state: state),
      ),
    );
  }

  bool _gradedJustNow(QuizState previous, QuizState current) {
    final QuizAnswer? before = previous.currentAnswer;
    final QuizAnswer? after = current.currentAnswer;
    return !(before?.isChecked ?? false) && (after?.isChecked ?? false);
  }

  void _onGraded(BuildContext context, QuizState state) {
    final RitualHaptic? haptic = answerHapticFor(state.currentAnswer);
    if (haptic == null) return;
    fireRitualHaptic(haptic, enabled: ritualHapticsEnabled());
  }

  Widget _body(
    BuildContext context, {
    required AppLocalizations strings,
    required QuizState state,
  }) => switch (state.status) {
    QuizStatus.loading => _skeleton(strings),
    QuizStatus.failed => _FailedOrEmpty(
      strings: strings,

      message: state.failure?.message ?? '',
      onRetry: () => context.read<QuizBloc>().add(QuizRetried(_language)),
    ),
    QuizStatus.ready ||
    QuizStatus.submitting => _quiz(context, strings: strings, state: state),
  };

  Widget _skeleton(AppLocalizations strings) => NeuralScaffold(
    padding: EdgeInsets.zero,
    child: EvaSkeleton(
      label: strings.quizLoading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Padding(
            padding: QuizHeader.appbarPadding,
            child: SizedBox(
              height: QuizHeader.chevTapSize,
              child: Stack(
                alignment: AlignmentDirectional.center,
                children: <Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: EvaBoneLine(
                      width: _skeletonChevronWidth,
                      height: _skeletonChevronHeight,
                    ),
                  ),
                  EvaBoneLine(
                    width: _skeletonCrumbWidth,
                    height: _skeletonCrumbHeight,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: EvaBoneLine(
                      width: _skeletonScoreWidth,
                      height: _skeletonScoreHeight,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: QuizHeader.dotsPadding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int bead = 0; bead < _skeletonBeads; bead++) ...<Widget>[
                  if (bead > 0) const SizedBox(width: _skeletonBeadGap),
                  EvaBoneLine(
                    width: bead == 0
                        ? _skeletonBeadWidth * _skeletonCurrentBeadFactor
                        : _skeletonBeadWidth,
                    height: _skeletonBeadHeight,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: CustomScrollView(
              slivers: <Widget>[
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: QuizPage.bodySidePadding,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: QuizPage.promptMaxWidth,
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                EvaBoneLine(height: _skeletonPromptHeight),
                                SizedBox(height: _skeletonPromptGap),
                                EvaBoneLine(height: _skeletonPromptHeight),
                                SizedBox(height: _skeletonPromptGap),
                                FractionallySizedBox(
                                  alignment: AlignmentDirectional.center,
                                  widthFactor: _skeletonPromptLastLineFactor,
                                  child: EvaBoneLine(
                                    height: _skeletonPromptHeight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: QuizPage.promptBottomGap),
                        for (
                          int option = 0;
                          option < _skeletonOptions;
                          option++
                        )
                          const Padding(
                            padding: EdgeInsets.only(
                              bottom: QuizPage.optionGap,
                            ),
                            child: EvaBoneBlock(height: _skeletonOptionHeight),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Padding(
            padding: QuizPage.ctaMargin,
            child: EvaBoneBlock(
              height: _skeletonCtaHeight,
              radius: QuizPage.ctaRadius,
            ),
          ),
        ],
      ),
    ),
  );

  static const double _skeletonChevronWidth = 9;

  static const double _skeletonChevronHeight = 14;

  static const double _skeletonCrumbWidth = 128;

  static const double _skeletonCrumbHeight = 12;

  static const double _skeletonScoreWidth = 34;

  static const double _skeletonScoreHeight = 10;

  static const int _skeletonBeads = 5;

  static const double _skeletonBeadWidth = 8;

  static const double _skeletonBeadHeight = 8;

  static const double _skeletonBeadGap = 8;

  static const double _skeletonCurrentBeadFactor = 3.25;

  static const double _skeletonPromptHeight = 18;

  static const double _skeletonPromptGap = 14;

  static const double _skeletonPromptLastLineFactor = 0.62;

  static const int _skeletonOptions = 4;

  static const double _skeletonOptionHeight = 60;

  static const double _skeletonCtaHeight = 44;

  Widget _quiz(
    BuildContext context, {
    required AppLocalizations strings,
    required QuizState state,
  }) {
    final QuizSession? session = state.session;
    if (session == null || state.isEmpty) {
      return _FailedOrEmpty(
        strings: strings,
        empty: true,
        onRetry: () => context.read<QuizBloc>().add(QuizRetried(_language)),
      );
    }

    final ReadingLanguage language = _language;
    final QuizAnswer? answer = state.currentAnswer;

    return NeuralScaffold(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          QuizHeader(
            crumb: strings.quizCrumb(session.reference),
            score: session.runningScore,
            total: session.questionCount,
            completed: session.answeredCount,
            current: state.currentIndex,
            language: language,
            strings: strings,
            onExit: widget.onExit,
          ),

          Expanded(
            child: EvaPullToRefresh(
              // A refresh is a **request to the same route** the quiz already
              // answered, so it is refused while the reader has an answer in
              // flight — the state machine's `QuizRefreshed` guard says no, and
              // a gesture that visibly completes and does nothing is a lie.
              // `status == ready` is the submitting half of that: `_body`
              // renders this surface for `submitting` too, and `isRefreshing`
              // alone would leave the gesture armed over a held submit.
              enabled: state.status == QuizStatus.ready && !state.isRefreshing,
              onRefresh: () => _refresh(context),
              semanticsLabel: strings.quizPullToRefresh,
              child: CustomScrollView(
                // **AlwaysScrollable, parented by Bouncing.** The question is
                // shorter than the viewport on every screen this ships on, so
                // under the default physics the page would not be draggable at
                // all and the gesture unreachable. Bouncing is also what lets
                // `pixels` go below `minScrollExtent`, which is what the
                // indicator reads.
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: <Widget>[
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: QuizPage.bodySidePadding,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: QuizPage.promptMaxWidth,
                              ),
                              child: Text(
                                answer?.question.prompt ?? '',
                                textAlign: TextAlign.center,
                                style: QuizPage.promptStyleFor(
                                  context,
                                  language,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: QuizPage.promptBottomGap),
                          for (final MapEntry<String, String> option
                              in (answer?.question.options ??
                                      const <String, String>{})
                                  .entries)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: QuizPage.optionGap,
                              ),
                              child: _optionCard(
                                context,
                                strings: strings,
                                answer: answer,
                                entry: option,
                                language: language,
                                state: state,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _Cta(
            strings: strings,
            language: language,
            cta: state.cta,

            graded: state.currentAnswer?.isChecked ?? false,
            finished: state.isSessionFinished,
            onPressed: () => _onCtaPressed(context, state),
          ),
        ],
      ),
    );
  }

  Widget _optionCard(
    BuildContext context, {
    required AppLocalizations strings,
    required QuizAnswer? answer,
    required MapEntry<String, String> entry,
    required ReadingLanguage language,
    required QuizState state,
  }) {
    final String letter = entry.key;
    final QuizOptionState optionState = QuizPage.optionStateFor(answer, letter);
    final bool open = answer?.isOpen ?? false;
    final String? suffix = QuizPage.verdictSuffixFor(strings, answer, letter);

    final QuizOptionCard card = QuizOptionCard(
      letter: letter,
      text: entry.value,
      state: optionState,
      language: language,

      enabled: open && state.status == QuizStatus.ready,
      onTap: () => context.read<QuizBloc>().add(QuizOptionSelected(letter)),

      semanticLabel: strings.optionLabel(
        letter: letter,
        text: entry.value,
        suffix: suffix,
      ),
    );

    if (!QuizOptionCard.isGraded(optionState)) return card;
    return Semantics(liveRegion: true, child: card);
  }

  void _onCtaPressed(BuildContext context, QuizState state) {
    final QuizBloc bloc = context.read<QuizBloc>();
    switch (state.cta) {
      case QuizCta.none:
        return;
      case QuizCta.check:
        HapticFeedback.mediumImpact();
        bloc.add(const QuizAnswerChecked());
      case QuizCta.next:
        HapticFeedback.lightImpact();
        bloc.add(const QuizAdvanced());
      case QuizCta.seeResults:
        HapticFeedback.lightImpact();

        final SubmitResult? result = state.lastResult;
        if (result == null) return;
        unawaited(_presentResult(result));
    }
  }

  Future<void> _presentResult(SubmitResult result) async {
    final ResultSheetAction? action = await ResultSheet.show(
      context,

      card: ResultSheet(
        result: result,
        onReflectAgain: () => Navigator.of(
          context,
          rootNavigator: true,
        ).pop(ResultSheetAction.reflectAgain),
        onBackHome: () => Navigator.of(
          context,
          rootNavigator: true,
        ).pop(ResultSheetAction.backHome),
      ),
    );

    if (!mounted) return;

    switch (action) {
      case ResultSheetAction.reflectAgain:
        context.read<QuizBloc>().add(QuizStarted(_language));
      case ResultSheetAction.backHome:
        unawaited(
          context.router.replaceAll(<PageRouteInfo>[
            const DockShellRoute(),
          ], updateExistingRoutes: false),
        );
      case null:
        break;
    }
  }
}

class _Cta extends StatefulWidget {
  const _Cta({
    required this.strings,
    required this.language,
    required this.cta,
    required this.graded,
    required this.finished,
    required this.onPressed,
  });

  final AppLocalizations strings;
  final ReadingLanguage language;

  final QuizCta cta;

  final bool graded;

  final bool finished;

  final VoidCallback onPressed;

  @override
  State<_Cta> createState() => _CtaState();
}

class _CtaState extends State<_Cta> {
  final ValueNotifier<bool> _hovered = ValueNotifier<bool>(false);

  final ValueNotifier<bool> _pressed = ValueNotifier<bool>(false);

  late final Listenable _feedback = Listenable.merge(<Listenable>[
    _hovered,
    _pressed,
  ]);

  @override
  void dispose() {
    _hovered.dispose();
    _pressed.dispose();
    super.dispose();
  }

  String get labelText => switch (widget.cta) {
    QuizCta.check => widget.strings.quizCheckAnswer,
    QuizCta.next => widget.strings.quizNextQuestion,
    QuizCta.seeResults => widget.strings.quizSeeResults,
    QuizCta.none => switch (widget.graded) {
      false =>
        widget.finished
            ? widget.strings.quizUnavailableSuffix
            : widget.strings.quizCheckAnswer,
      true => widget.strings.quizNextQuestion,
    },
  };

  bool get hasStar =>
      widget.cta == QuizCta.seeResults &&
      widget.language == ReadingLanguage.english;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.cta != QuizCta.none;
    final Color ink = context.colors.emberInk;
    final TextStyle style = ctaStyle(context);

    final bool still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final Widget label = hasStar
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: Text(
                  labelText,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
              const SizedBox(width: QuizPage.ctaStarGap),
              FourPointedStar(size: QuizPage.ctaStarSize, color: ink),
            ],
          )
        : Text(
            labelText,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          );

    final Widget button = Semantics(
      button: true,
      enabled: enabled,
      label: labelText,

      onTap: enabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: Listener(
        onPointerDown: enabled ? (_) => _pressed.value = true : null,
        onPointerUp: enabled ? (_) => _pressed.value = false : null,
        onPointerCancel: enabled ? (_) => _pressed.value = false : null,
        child: ListenableBuilder(
          listenable: _feedback,
          builder: (BuildContext context, Widget? child) => AnimatedScale(
            scale: _pressed.value ? QuizPage.ctaPressedScale : 1.0,
            duration: still ? Duration.zero : EvaMotion.fast,
            curve: EvaMotion.interactiveCurve,
            child: Opacity(
              opacity: enabled ? 1 : QuizPage.ctaDisabledOpacity,
              child: Padding(
                padding: QuizPage.ctaMargin,
                child: MouseRegion(
                  cursor: enabled
                      ? SystemMouseCursors.click
                      : MouseCursor.defer,
                  onEnter: enabled ? (_) => _hovered.value = true : null,
                  onExit: enabled ? (_) => _hovered.value = false : null,
                  child: ExcludeSemantics(
                    child: EvaFocusRing(
                      enabled: enabled,
                      radius: QuizPage.ctaRadius,
                      child: EvaInk(
                        onPressed: enabled ? widget.onPressed : null,
                        borderRadius: BorderRadius.circular(QuizPage.ctaRadius),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _hovered.value
                                ? ink.withValues(
                                    alpha: QuizPage.ctaHoverFillAlpha,
                                  )
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              QuizPage.ctaRadius,
                            ),
                            border: Border.all(
                              color: ink.withValues(
                                alpha: QuizPage.ctaBorderAlpha,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: QuizPage.ctaPadding,
                            child: Center(child: label),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return EvaAnimate(
      effects: <Effect<dynamic>>[MotionMoment.routine.fadeIn()],
      child: button,
    );
  }

  TextStyle ctaStyle(BuildContext context) {
    final TextStyle base = Theme.of(context).textTheme.labelMedium!.copyWith(
      fontSize: QuizPage.ctaFontSize,
      letterSpacing: Directionality.of(context) == TextDirection.rtl
          ? 0
          : QuizPage.ctaLetterSpacing,
      fontFamily: switch (widget.language) {
        ReadingLanguage.english => EvaTypography.monoFamily,
        ReadingLanguage.arabic => EvaTypography.arabicFamily,
      },
      color: context.colors.emberInk,
    );
    return base;
  }
}

class _FailedOrEmpty extends StatelessWidget {
  const _FailedOrEmpty({
    required this.strings,
    required this.onRetry,
    this.message,
    this.empty = false,
  });

  final AppLocalizations strings;
  final VoidCallback onRetry;

  final String? message;

  final bool empty;

  @override
  Widget build(BuildContext context) => NeuralScaffold(
    padding: EdgeInsets.zero,
    child: Center(
      child: empty
          ? EmptyState(
              icon: Icons.help_outline,
              title: strings.quizNoQuestionsTitle,
              message: strings.quizNoQuestionsMessage,
            )
          : ErrorView(
              message: message ?? '',
              onRetry: onRetry,
              retryLabel: strings.quizRetry,

              retryFamily: arabicAwareFamily(
                Directionality.of(context),
                EvaTypography.uiFamily,
              ),
            ),
    ),
  );
}
