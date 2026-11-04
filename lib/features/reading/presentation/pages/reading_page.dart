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
import 'package:evangelion/features/reading/presentation/widgets/verse_line.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The reading sanctuary, rebuilt against `eva/redesign.html:540-560`.
///
/// ## THE SCREEN IS A **COLUMN**, AND EVERY PART OF IT FOLLOWS FROM THAT
///
/// `:128` gives `.route` `display:flex; flex-direction:column; overflow:hidden`,
/// and the reader's five children are in source order: `.appbar`, `.appbar.sub`,
/// `.versebox`, `.qcta`, `.pill`. Only `.versebox` grows — `:159` gives it
/// `flex:1` and `overflow-y:auto` — so it is the screen's only scrollable and the
/// other four keep their own heights, pinned top and bottom.
///
/// The previous version was a `Stack` over a scaffold with a header, a controls
/// row, a passage block and a *sticky* CTA floated above the lot. Nothing here is
/// floating: the CTA and the pill are siblings of the list, and the list scrolls
/// between them.
@RoutePage()
class ReadingPage extends StatelessWidget {
  const ReadingPage({super.key, this.cubit});

  /// The cubit, or `null` to resolve the registered singleton — the same two
  /// sources for one cubit `HomePage` uses, and for its reason.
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

/// Everything below the scaffold: the two bars, the verses, the CTA, the pill.
///
/// A [StatefulWidget] for two reasons, and every one of them is a **clock or a
/// measurement** with nowhere else to live: the entrance stagger
/// (`eva/redesign.html:1383`) and focus mode (`:1286-1294`).
///
/// ## AND THE LOAD FIRES FROM `didChangeDependencies`, NOT `initState`
///
/// `Localizations.localeOf` is an inherited-widget lookup and Flutter forbids
/// those in `initState`. The fix is the phase the framework names for a lookup,
/// and it is also the phase that fires **on a locale change** — the trigger that
/// makes a language chosen in `/settings` reach this screen. The pill's `EN`/`ع`
/// dial is **local to this screen** and does not move the app's locale, so it
/// dispatches its own load rather than waiting for this phase.
///
/// Guarded on the **locale** and not on the arm: the dial may have moved the
/// passage to the other arm while the locale stayed put, and a rebuild of this
/// screen must not drag the passage back to the locale's arm. Only an actual
/// locale change re-seeds it.
class _ReadingBody extends StatefulWidget {
  const _ReadingBody();

  @override
  State<_ReadingBody> createState() => _ReadingBodyState();
}

class _ReadingBodyState extends State<_ReadingBody> {
  /// The locale this screen last followed into its arm.
  ///
  /// **A field and not a getter**, because [didChangeDependencies] has to tell
  /// "the locale moved" from "this screen rebuilt": the dial can move the
  /// passage to the other arm while the locale stays put, and re-reading the
  /// locale on every dependency change would drag the passage back.
  Locale? _locale;

  /// The arm **on screen** — the dial's truth, and the page's own.
  ///
  /// ## WHY THIS IS A FIELD AND NOT ANOTHER LOCALE READ
  ///
  /// Because the reader can change it **without changing the locale**:
  /// `eva/redesign.html:554`'s dial is on the screen's own face, and
  /// `:1477-1480`'s `data-l` buttons set the arm in place. The dial is local to
  /// this screen by design — choosing Arabic scripture here does not repaint the
  /// app's chrome or move the quiz's surrounding copy — so the locale cannot be
  /// its owner.
  ///
  /// [didChangeDependencies] seeds it **only when the locale actually changes**,
  /// which is how a language chosen in `/settings` still reaches this screen.
  ///
  /// **And a [ValueNotifier] and not a field**, because the page's own `build`
  /// must not run when the dial moves: a whole-page rebuild redraws the scaffold
  /// and every verse. The notifier's only consumer is the dial itself.
  final ValueNotifier<ReadingLanguage> _arm = ValueNotifier<ReadingLanguage>(
    ReadingLanguage.english,
  );

  /// The reader's font step, read back out of the installed scaler.
  ///
  /// ## WHY A GETTER AND NOT A FIELD
  ///
  /// A field would have to be kept in step with `UserSettings`, and there is one
  /// writer of that value in the process (`SettingsCubit`). Reading it means this
  /// screen cannot hold a stale copy: `MediaApp`'s `builder` installs
  /// `evaScalerFor(step)`, and `fontStepFromScaler` is the table's own inverse.
  int get _fontStep => fontStepFromScaler(MediaQuery.textScalerOf(context));

  /// How many verses have finished their reveal.
  ///
  /// **A count and not a set of indices**, because `reading_focus.dart`'s schedule
  /// is strictly increasing (`80 + 25n`), so the revealed set is always a prefix
  /// and a count is the whole of it. A set could describe a state the prototype
  /// cannot reach, and a screen that reaches it has a bug nobody would notice.
  ///
  /// **And a [ValueNotifier] and not a field**, for the same reason as [_arm]:
  /// the entrance fires **once per verse** — thirty times for a long chapter —
  /// and a `setState` per verse rebuilt the entire screen thirty times in the
  /// first second. The notifier's only consumers are the verse rows.
  final ValueNotifier<int> _revealed = ValueNotifier<int>(0);

  /// The passage whose entrance is running or has run, so it runs **once** per
  /// passage rather than on every state change.
  ///
  /// **Keyed on the reading id and not on the state object**, because the state is
  /// freezed and a new instance arrives on every emit — including the font step's
  /// and the focus timer's, which would restart a reader's stagger every time they
  /// adjusted their text size.
  String? _entranceFor;

  /// The verse the reader last selected — `:1385-1386`'s `.hot`.
  ///
  /// **`null` until one is chosen, and that is the prototype's own default**:
  /// nothing opens a sheet with a verse selected, and `:1443`'s 460 ms timer adds
  /// `.hot` to the verse that was tapped.
  ///
  /// **And a [ValueNotifier] and not a field**, for the same reason as [_arm]:
  /// a tap on a verse must not rebuild the screen around it.
  final ValueNotifier<int?> _hot = ValueNotifier<int?>(null);

  /// Whether focus mode is dimming the chrome. `:1292` adds `.focus` after the
  /// idle delay; `:1290` removes it on any pointer press.
  ///
  /// **And a [ValueNotifier] and not a field**, because the idle timer fires it
  /// on **every** idle period, and the consumer is a single `AnimatedOpacity`.
  /// A `setState` here rebuilt the whole screen — the scaffold and every
  /// verse — to change one number on one widget.
  final ValueNotifier<bool> _focusDim = ValueNotifier<bool>(false);

  /// The idle timer behind [_focusDim]. See [_poke].
  Timer? _idle;

  /// The timer chain running the entrance stagger.
  Timer? _stagger;

  /// Whether the bookmark is lit — `:154`'s `.iconbtn.lit`.
  ///
  /// **Local state and not persisted, and that is a recorded gap rather than an
  /// oversight**: `:1394`'s toggle calls `haptic(12)` and a toast and nothing
  /// else, and §2's route table has no bookmark endpoint — so a stored bookmark
  /// would be a fiction in the one place this screen is otherwise entirely real.
  /// It survives a rebuild and nothing else.
  ///
  /// **And a [ValueNotifier] and not a field**, because the consumer is a
  /// single icon in the app bar and the producer is a single tap.
  final ValueNotifier<bool> _bookmarked = ValueNotifier<bool>(false);

  /// The two notifiers whose changes alter what a **row** looks like.
  ///
  /// **Created once, and not per build** — `Listenable.merge` allocates, and a
  /// per-build merge would allocate on every rebuild of the list, which is the
  /// churn `neural_motion.dart`'s `repaint` getter exists to remove.
  late final Listenable _verseListenable = Listenable.merge(<Listenable>[
    _hot,
    _revealed,
  ]);

  /// The verse rows, cached so an unchanged row is handed back **identical**.
  ///
  /// ## WHY THIS EXISTS, AND THE NUMBER THAT PROVED IT
  ///
  /// `ListView.builder` re-runs its `itemBuilder` for **every built index**
  /// whenever the list rebuilds, and a fresh widget instance is a rebuilt
  /// subtree: Flutter's `Element.update` short-circuits only when the new
  /// widget is the **same instance**. So a list that rebuilt handed every
  /// visible verse a new `VerseLine`, and every visible verse re-derived its
  /// `TextStyle`, re-built its `TextSpan` tree and re-laid out its paragraph.
  ///
  /// **Measured:** one tap on a verse rebuilt **211 widgets** — every visible
  /// verse, the app bar, the pill, the CTA, the scaffold and the entire
  /// starfield. That number is the reason this cache exists.
  ///
  /// ## HOW THE CACHE DECIDES WHETHER A ROW CHANGED
  ///
  /// By a **signature** — the two booleans that make a row what it is: is it
  /// revealed, is it the hot one. A row whose signature
  /// is unchanged is handed back **the same instance**, and the framework's
  /// short-circuit does the rest. A row whose signature changed is rebuilt and
  /// the cache entry replaced.
  final Map<int, Widget> _verseRows = <int, Widget>{};

  /// The signature each cached row was built with.
  final Map<int, (bool, bool)> _verseRowSignatures = <int, (bool, bool)>{};

  /// The **ritual slice**, cached for the pointer callbacks.
  ///
  /// **A field and not a lookup at the point of use**, because a slice lookup
  /// is a *dependent* lookup and the pointer handlers and the idle timer are
  /// not places where registering a dependency is allowed. The nullable
  /// form is honest about the window before the first build, and every read
  /// falls back to the same default `UserSettings` carries.
  RitualSettings? _ritualSettings;

  /// The reader's focus delay, as of the last build.
  ///
  /// **A field for [_ritualSettings]'s reason**: the idle timer is armed from a
  /// pointer callback and from a post-frame callback, and neither may register
  /// a dependency.
  Duration _focusDelay = const Duration(seconds: 4);

  /// The aurora's scene, cached for the focus dim.
  ///
  /// **A field and not a lookup at the point of use**, because
  /// `NeuralMotionScope.of` is a *dependent* lookup and the idle timer is
  /// armed from a pointer callback — where registering a dependency is not
  /// allowed.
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

  /// Dispatches `load` for [language] and moves the dial onto it.
  void _load(ReadingLanguage language) {
    _arm.value = language;
    context.read<ReadingCubit>().load(language);
  }

  /// The dial's write: the arm changes here, immediately, and **nowhere else**.
  ///
  /// `eva/redesign.html:1477-1480`'s `data-l` buttons set `lang` and re-render
  /// in place, and [_arm] is this client's `lang`: the notifier moves the thumb
  /// on the frame the reader taps it rather than on the frame a store answers.
  ///
  /// **And the app's locale is deliberately untouched.** `UserSettings.language`
  /// is the *app's* language — the chrome, the strings, the direction — and this
  /// dial chooses the *corpus* arm. Writing the setting here switched the whole
  /// app and made a reading control into an app-wide one; the arm stays on this
  /// screen and travels to `/quiz` in the route's query string.
  void _onLanguageChanged(ReadingLanguage chosen) {
    _load(chosen);
  }

  @override
  void dispose() {
    // **Every** timer this class owns. `flutter_test` fails a test on a pending
    // timer, which is the cheap half; the other half is a reader who leaves the
    // screen inside the entrance stagger and returns to a state advancing against
    // a disposed object.
    _idle?.cancel();
    _stagger?.cancel();
    // ## AND THE **FOCUS DIM** IS RELEASED
    //
    // The aurora's dim is a count (`LumenScene.dimFocus`), and a reader who
    // leaves the sanctuary inside the idle window would otherwise leave the
    // whole app dimmed. The prototype's `focusDim` is a global flag with the
    // same problem — and the same answer, which is that the next `poke()`
    // clears it — except that this client's reader may never come back.
    if (_focusDim.value) {
      _scene?.undimFocus();
    }
    // ## THE **FIVE NOTIFIERS**, AND WHY THEY ARE DISPOSED HERE
    //
    // A `ValueNotifier` that outlives its `State` keeps its listeners alive,
    // and a listener that outlives the element it belongs to is a listener that
    // fires into a disposed tree. The framework does not own these — they are
    // this class's — so this class disposes them, in the same place it
    // disposes its timers.
    _hot.dispose();
    _revealed.dispose();
    _focusDim.dispose();
    _bookmarked.dispose();
    _arm.dispose();
    super.dispose();
  }

  /// Runs `eva/redesign.html:1383`'s stagger, once per passage.
  ///
  /// ```js
  /// [...el('verseBox').children].forEach((v,i)=>setTimeout(()=>v.classList.add('in'),80+i*25));
  /// ```
  ///
  /// **One timer, chained** — not `verseEntranceSchedule` mapped over six timers.
  /// The schedule is a pure list of delays (`reading_focus.dart` owns the
  /// arithmetic and its 37 tests), and this walks it, so the *numbers* are TDD'd
  /// and the *walking* is a loop a reader can follow. Six timers would fire in one
  /// frame and produce the same result with a fifth of the bookkeeping.
  ///
  /// **[immediate] is the calm and reduced-motion branch** (`:1382`): every verse
  /// `.in` synchronously, because the reader asked for no stagger.
  /// `NeuralMotionScope` publishes the same setting the prototype's three paths
  /// to it arrive at (`:882`, `:1490`, `:1530-1532`).
  void _runEntrance(ScriptureText passage) {
    _stagger?.cancel();
    final int count = passage.verses.length;
    if (count == 0) return;
    // `MediaQuery.disableAnimations` and not the app's reduced-motion setting:
    // this is a **per-gesture** question about whether to animate, and the OS
    // signal is the one a screen can read without owning the settings store. The
    // prototype's `:882`, `:1490` and `:1530-1532` are three paths to the same
    // branch, and the harness's `disableAnimations:` flag drives this one.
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

  /// Arms focus mode's idle timer, and disarms it on any press.
  ///
  /// ```js
  /// // eva/redesign.html:1288-1294, verbatim
  /// function poke(){
  ///   const s=el('screen');
  ///   if(s.classList.contains('focus')){ s.classList.remove('focus'); focusDim=false; }
  ///   clearTimeout(idleT);
  ///   if(cur==='reader') idleT=setTimeout(()=>{ s.classList.add('focus'); focusDim=true; },focusDelay*1000);
  /// }
  /// el('screen').addEventListener('pointerdown',poke);
  /// ```
  ///
  /// **Four seconds, and `:1287` is the only place that is written.** `:683` is
  /// a `<input type="range" min="2" max="15" value="4">` with **no `oninput`
  /// anywhere in the file** — an unwired intent — so this port takes the value the
  /// prototype actually runs. Task 5.7 wires the range and [focusIdleDelay] is
  /// where the wired value lands.
  ///
  /// ## AND THE DELAY IS NOW **THE READER'S CHOICE**
  ///
  /// Phase 7 wired it: `_focusDelay` carries
  /// `UserSettings.focusDelaySec`, the Workshop's own 2…15 second range
  /// (`:683`), and a reader who asks for fifteen seconds gets fifteen. The
  /// constant below is the **default** the range starts at and not the delay
  /// the screen uses.
  void _poke() {
    _idle?.cancel();
    _setFocusDim(false);
    _idle = Timer(_focusDelay, () {
      if (!mounted) return;
      _focusDim.value = true;
      // ## THE **AMBIENT** DIMS TOO, AND NOT ONLY THE CHROME
      //
      // `eva/redesign.html:891` — `base=ambBase*bright*vesp*(focusDim?0.45:1)`
      // — the focus mode's half of the aurora's intensity. The chrome's dim
      // (`:176`) and the aurora's dim are the **same flag** in the prototype
      // (`focusDim`, `:884`), and this client keeps them as one.
      _scene?.dimFocus();
    });
  }

  /// Whether the screen is dimmed, and whether the aurora is told about it.
  ///
  /// **One flag and one call**, because the prototype has one flag
  /// (`eva/redesign.html:884`) and two consequences for it: the chrome's
  /// opacity (`:176`) and the aurora's intensity (`:891`).
  void _setFocusDim(bool dimmed) {
    if (_focusDim.value == dimmed) return;
    if (mounted) _focusDim.value = dimmed;
    if (dimmed) {
      _scene?.dimFocus();
    } else {
      _scene?.undimFocus();
    }
  }

  /// Reports a new font step, through the app's settings.
  ///
  /// **`SettingsScope` and not the settings cubit**, because §3 forbids
  /// `features/reading` from naming `features/settings` and `tool/verify_purity.sh`
  /// Gate 2 fails on the line. `lib/app/settings_scope.dart` is the
  /// composition-root seam that exists for exactly this case.
  void _onFontStepChanged(int step) {
    // `eva/redesign.html:1396-1397` — `el('fPlus').onclick=()=>{…;haptic(10)};`
    // and `el('fMinus')` likewise. The tick is on the **press**, so it is
    // fired here rather than after the write.
    fireRitualHaptic(
      RitualHaptic.fontStep,
      enabled: _ritualSettings?.haptics ?? true,
    );
    // `unawaited` because §4 forbids dropping a `Future` as a bare expression
    // statement, and the write is fire-and-forget from here: the optimistic emit
    // in `SettingsCubit.apply` has already moved the app's scale by the time the
    // next frame runs.
    unawaited(SettingsScope.handleOf(context).setFontStep(step));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    // ## THE READER'S COMFORT, READ **ONCE** AND WATCHED
    //
    // `SettingsScope.ritualOf` is a dependent lookup, so this registers the
    // page's dependency on the ritual slice: when the reader changes a comfort
    // preference in `/settings`, the scope announces, this page rebuilds, and
    // the passage is drawn with the new shape. **A page pumped bare would not
    // rebuild** — `ritualOf`'s locator fallback is not watched, and
    // `settings_harness.dart`'s header records that warning — so the reading
    // harness installs the scope.
    //
    // The value is also stashed for the pointer callbacks, which cannot depend
    // on an inherited widget mid-gesture: see [_ritualSettings].
    //
    // **AND IT IS THE RITUAL SLICE, NOT THE WHOLE RECORD.** The page draws the
    // reader's comfort settings and nothing else — so it depends on the ritual
    // slice, and a change to a preference the page does not draw no longer
    // rebuilds it.
    final RitualSettings ritual = SettingsScope.ritualOf(context);
    _ritualSettings = ritual;
    // **The reader's own focus delay**, read with the rest of the settings.
    _focusDelay = Duration(seconds: ritual.focusDelaySec);

    // ## THE CUBIT'S HALF, AND **ONLY** THE CUBIT'S HALF
    //
    // The scaffold used to live **inside** the `BlocBuilder`, so every emit of
    // `ReadingCubit` rebuilt it: the scaffold re-ran its inherited lookups.
    //
    // **Measured:** one tap on a verse rebuilt the whole screen — the scaffold
    // included. That number is why the scaffold is hoisted above the builder.
    //
    // The scaffold reads the **ritual slice**, never `ReadingState` — so it is
    // hoisted above the builder, and only the content that actually reads the
    // cubit is left inside it.
    //
    // The pointer that arms focus mode, wrapping the scaffold rather than
    // sitting inside it: `:1294` listens for the **press itself** on the
    // screen, not for a tap some child may have consumed — a pointer that
    // lands on a verse and is swallowed by that verse's own gesture still
    // counts as the reader being there. A [Listener] and not a
    // `GestureDetector` because it wants the pointer, not the gesture arena.
    return Listener(
      onPointerDown: (PointerDownEvent _) => _poke(),
      child: NeuralScaffold(
        // `EdgeInsets.zero`: the route's own `padding` is `:142`'s and
        // `:159`'s, transcribed by the two widgets that own them, and a second
        // inset here would compose with them.
        padding: EdgeInsets.zero,
        // One full-size child, so no [Stack]: the scaffold's child is the
        // builder, and there is nothing behind it to layer against.
        child: BlocBuilder<ReadingCubit, ReadingState>(
          // ## THE **THREE** FIELDS THE CONTENT ACTUALLY READS
          //
          // `ReadingState` carries four, and the fourth —
          // `textSizePanelOpen` — is **read by nobody in `lib/`**:
          // `ReadingCubit.toggleTextSizePanel` has no caller outside the
          // test suite, so every call rebuilt the entire screen for a
          // value nothing renders. This predicate is what makes that
          // call cost nothing, and the field stays in the state so the
          // cubit's own suite and the freezed-equality gate keep passing.
          buildWhen: (ReadingState previous, ReadingState current) =>
              previous.status != current.status ||
              previous.scripture != current.scripture ||
              previous.failure != current.failure,
          builder: (BuildContext context, ReadingState state) {
            final ScriptureText? passage = state.scripture;

            // The entrance runs **once per passage**, keyed on its reading
            // id — see [_entranceFor]'s note on why a state comparison
            // would not do.
            if (passage != null && _entranceFor != passage.readingId) {
              _entranceFor = passage.readingId;
              // **The row cache goes with the passage** — a new passage
              // means new rows.
              _verseRows.clear();
              _verseRowSignatures.clear();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                _runEntrance(passage);
                // **`:1377` arms focus mode on entry**, not on the first
                // press: `enterReader(){ renderVerses(); observeVerses();
                // poke(); ... }`. A reader who opens the passage and
                // reads without touching anything is exactly the reader
                // focus mode exists for, so arming the idle timer only
                // from `onPointerDown` would make the mode unreachable
                // for them. [_poke] carries the four seconds and
                // `:683`'s unwired slider.
                _poke();
              });
            }

            return Column(
              children: <Widget>[
                _bars(context, strings, state),
                Expanded(child: _body(context, strings, state)),
                // ## AND THE CTA IS GATED ON A QUESTION, NOT ON A PASSAGE
                // `questionCount == 0` is reachable: `TodayReadingMapper`
                // **skips** an unreadable question rather than refusing the
                // passage (recorded decision 40), so four unreadable questions
                // report zero — and "Begin reflection" was still offered, so a
                // reader with nothing to reflect on was invited into an empty
                // quiz. The passage is untouched; the invitation goes.
                if (passage != null && passage.questionCount > 0)
                  ReadingQuizCta(
                    caption: strings.quizCaption(passage.questionCount),
                    // **The CTA navigates and carries the arm with it**: Phase 6
                    // replaced this with the route's own builder, and
                    // `:1404`'s `el('qcta').onclick = () => openQuiz()` has its
                    // analogue in the client that has built `/quiz` against the
                    // redesign. The dial is local to this flow, so the quiz is
                    // told which arm to load rather than inferring it from the
                    // app's chrome.
                    onPressed: () => unawaited(
                      context.router.pushPath(
                        '${AppRoutes.quiz}?$quizLanguageQuery=${_arm.value.code}',
                      ),
                    ),
                  ),
                // **The dial's arm is a notifier**, and the pill is wrapped in
                // it: the dial is the one control whose change must move a
                // thumb on the frame the reader taps it, and a `setState`
                // would have rebuilt the whole screen to do it.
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
                        // **The dial is local to the reading flow.** `eva/redesign.html:1477-1480`'s
                        // `data-l` buttons set `lang` and re-render in place; this
                        // client's dial moves [_arm] and re-issues the screen's own
                        // load, leaving the app's locale — and therefore the chrome,
                        // the strings and the direction — where the reader put it in
                        // `/settings`. The chosen arm travels to `/quiz` in the
                        // route's query string.
                        onLanguageChanged: _onLanguageChanged,

                        // **`onListen` is deliberately not passed**, and that is
                        // the whole of that control in this build: there is no audio
                        // in the prototype and none here, so the button ships inert
                        // with its accessible name carrying the reason. The analyzer
                        // calls the omitted argument redundant and it is right — the
                        // *record* belongs in this comment and in
                        // `reading_pill.dart`'s doc, which carries the `grep` that
                        // established it and why the `.wave` is not built either.
                      ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The two bars, and the chrome dimming focus mode applies to them.
  ///
  /// `:176` — `.screen.focus .appbar,.screen.focus .pill,.screen.focus .qcta
  /// {opacity:.2;transition:opacity .9s var(--e-out)}` — dims **three** things
  /// and the verse rows are not among them. `:177` is the rule that *would* have
  /// touched them, and it is the one the plan records as the defect to correct
  /// (1.000:1 in focus).
  ///
  /// **Only the bars are dimmed here**, which is faithful to `:176` and is also
  /// the whole of the correction: the CTA and the pill carry
  /// [chromeDimOpacity] from the same constant, and `VerseLine`'s three-state enum
  /// is what makes "the verses are not dimmed" expressible rather than accidental.
  Widget _bars(
    BuildContext context,
    AppLocalizations strings,
    ReadingState state,
  ) {
    final ScriptureText? passage = state.scripture;

    // ## THE DIM IS A NOTIFIER, AND **ONLY** THE DIM IS A NOTIFIER
    //
    // The chrome's opacity is the whole of what `_focusDim` reaches on this
    // screen — so the `AnimatedOpacity` is wrapped in it, and the app bar is
    // **not** rebuilt by an idle tick. The idle timer fires every
    // `focusDelaySec` of a reader who is not touching the screen, and it used
    // to rebuild the whole screen — the scaffold and every verse.
    return ValueListenableBuilder<bool>(
      valueListenable: _focusDim,
      builder: (BuildContext context, bool focusDim, Widget? child) =>
          AnimatedOpacity(
            opacity: focusDim ? chromeDimOpacity : 1,
            duration: focusDimTransition,
            curve: EvaMotion.interactiveCurve,
            // **And the bookmark is a notifier too**, because its consumer is a
            // single icon and a `setState` reached the whole screen to change it.
            child: ValueListenableBuilder<bool>(
              valueListenable: _bookmarked,
              builder: (BuildContext context, bool bookmarked, Widget? child) =>
                  ReadingAppBar(
                    // `:1345` — `bookTitle(b)`. **The passage's own reference, and there is
                    // no better source**: §2's route table has no endpoint that enumerates
                    // books, so a book *name* here would be the catalogue fiction ADR-0022
                    // removed from `/`.
                    title: passage?.reference ?? '',
                    meta: strings.crumbMeta(
                      // **The book number, not a category word** — and the divergence from
                      // `:1346`'s `CATS[b.cat][li()]` is real. That clause is a `/`-side
                      // fiction (`LibraryCategory.label`, which `home_l10n.dart` owns because
                      // the `CATS` table is shared); a passage carries no category at all, and
                      // inventing one here would put a second book's metadata on a screen whose
                      // data is real. The number is what the passage knows.
                      category: passage == null || passage.verses.isEmpty
                          ? '—'
                          : '${passage.verses.first.bookNumber}',
                      verses: passage?.verses.length ?? 0,
                    ),
                    onBack: () => unawaited(context.router.maybePop()),
                    onBookmarkToggled: () {
                      // `eva/redesign.html:1394` — `el('bmBtn').onclick=function(){
                      // this.classList.toggle('lit'); haptic(12); … }`.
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

  /// The screen's only scrollable — `.versebox`, `:159`.
  Widget _body(
    BuildContext context,
    AppLocalizations strings,
    ReadingState state,
  ) => switch (state.status) {
    // **The wait is the passage's own shape** — a column of verses with their
    // numerals, drawn at `:159`'s inset. The spinner this replaces said only
    // "wait"; the bones say what is coming and how much of the screen it will
    // take, so the passage lands in the box they were holding instead of
    // replacing a small centred ring with a tall column.
    ReadingStatus.loading => _readingSkeleton(strings),
    ReadingStatus.failed => Center(
      child: Padding(
        // `:159`'s own horizontal padding, so the failure sits on the inset the
        // verses would have.
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: ErrorView(
          message: state.failure?.message ?? '',
          // The failure's **message**, not a string from the table — Phase 6's
          // precedent, and `reading_page_test.dart`'s failure rows: the mapper
          // writes "Could not read today's reading: `verses` is absent …" and
          // inventing a sentence here would hide the field that is actually wrong.
          onRetry: () => context.read<ReadingCubit>().retry(_arm.value),
          retryLabel: strings.readingRetry,
          // The label is the string table's, and on the Arabic arm it is Arabic
          // text in a button whose only family knob this is.
          // **`arabicAwareFamily` and not a new switch** — the deleted
          // `StickyCta.ctaFamilyFor` answered the same question per arm
          // (`uiFamily` / `arabicFamily`), and that is exactly what the helper is;
          // reusing it is what keeps a fourth call site from becoming a fourth
          // answer.
          retryFamily: arabicAwareFamily(
            Directionality.of(context),
            EvaTypography.uiFamily,
          ),
        ),
      ),
    ),
    ReadingStatus.ready => switch (state.scripture) {
      // **A ready answer with no verses is an empty reading, not a load.** The
      // mapper normally turns that body into `failed`, so this arm is defensive
      // — and it exists because the alternative is an empty scrollable, which
      // looks exactly like a rendering fault.
      final ScriptureText passage when passage.verses.isEmpty => Center(
        child: EmptyState(
          icon: Icons.menu_book_outlined,
          title: strings.readingEmptyTitle,
          message: strings.readingEmptyMessage,
        ),
      ),
      final ScriptureText passage => _verseList(context, passage),
      // `ready` is only emitted with a passage (`ReadingCubit.load`'s one ready
      // emit), so a `null` here is the same defence as the empty arm above.
      null => Center(
        child: EmptyState(
          icon: Icons.menu_book_outlined,
          title: strings.readingEmptyTitle,
          message: strings.readingEmptyMessage,
        ),
      ),
    },
  };

  /// The wait, drawn as the verses that are coming.
  ///
  /// Three verses of three lines each. Three is the count that reads as *"a
  /// passage"* without claiming how long today's is, and the lines are drawn at
  /// the text's glyph core with a gap that approximates its leading — the same
  /// relationship [EvaSkeleton.lineHeight] records for the design system.
  ///
  /// The first line starts one numeral to the right, because that is where the
  /// real verse's first line starts: `:1361` puts the numeral **inline**, so
  /// only the opening line is inset. The last line is short for the same reason
  /// a paragraph's is — the answer is prose, and prose does not end flush.
  Widget _readingSkeleton(AppLocalizations strings) => EvaSkeleton(
    label: strings.readingLoading,
    child: ListView.separated(
      // `:159`'s own inset, so the bones hold the box the passage will fill.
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

  /// How many verse shapes the skeleton draws before the passage lands.
  static const int _skeletonVerses = 3;

  /// The glyph core of a 20px verse line, and the leading between two bones.
  static const double _skeletonLineHeight = 14;

  static const double _skeletonLineGap = 12;

  /// The space between two verses — `VerseLine.verseGap` plus the line box the
  /// last bone does not fill.
  static const double _skeletonVerseGap = 18;

  /// The numeral's bone: `VerseLine.numeralSize`'s 9.5px face, and the side
  /// bearing the real run adds before the text.
  static const double _skeletonNumeralWidth = 12;

  static const double _skeletonNumeralHeight = 9;

  static const double _skeletonNumeralGap = 7;

  /// Where the passage's last line stops, as a fraction of the column.
  static const double _skeletonLastLineFactor = 0.62;

  /// The verses themselves, revealed by the entrance schedule above.
  Widget _verseList(BuildContext context, ScriptureText passage) {
    // ## THE BREATH GUIDE'S ANCHOR
    //
    // `eva/redesign.html:1372-1376` — `setBreathUnder(p)` removes every
    // existing `.breath` and puts a new one **after** the verse `p`. The
    // prototype calls it from `openSheet` (the verse the reader selected), so
    // the guide belongs to **one** verse: the selected one.
    //
    // **And the reader's own switch decides whether there is one at all** —
    // `UserSettings.breathGuide`, the Workshop's `:685`.
    // ## THE LIST IS UNDER A [ListenableBuilder], AND THE **CACHE** IS WHAT
    // ## MAKES THAT CHEAP
    //
    // The two notifiers change what a **row** looks like, so the list has to
    // rebuild when they change — and a rebuild re-runs `itemBuilder` for every
    // built index. **The cache is what keeps that cheap**: a row whose
    // signature is unchanged is handed back **the same widget instance**, and
    // Flutter's `Element.update` short-circuits on an identical widget, so its
    // subtree is not rebuilt at all.
    return ListenableBuilder(
      listenable: _verseListenable,
      builder: (BuildContext context, Widget? child) {
        // ## THE ANCHOR IS COMPUTED **HERE**, AND THAT IS THE POINT
        //
        // The anchor is the verse the guide hangs under, and it moves with
        // the selection — so it has to be recomputed **inside** this builder,
        // which is the one that re-runs when the selection changes. Computed
        // outside it, it would be a **stale** local: the list would rebuild
        // with the anchor the reader had *before* the tap, and the guide
        // would never appear.
        final int? anchor = (_ritualSettings?.breathGuide ?? true)
            ? _hot.value
            : null;
        final int anchorIndex = anchor == null
            ? -1
            : passage.verses.indexWhere((Verse v) => v.number == anchor);
        return ListView.builder(
          // `:159` — `padding: 14px 26px 12px`. **14 and 26 are not spacing
          // tokens**, for the reason `VerseLine.verseGap` records.
          padding: const EdgeInsets.fromLTRB(26, 14, 26, 12),
          // **One extra row, and it is the guide.** A `Column` around each verse
          // would have changed **every** verse's layout to accommodate one
          // verse's guide, and the reading harness measures those verses.
          itemCount: passage.verses.length + (anchorIndex >= 0 ? 1 : 0),
          itemBuilder: (BuildContext context, int index) {
            if (anchorIndex >= 0 && index == anchorIndex + 1) {
              return const BreathGuideLine();
            }
            final int verseIndex = anchorIndex >= 0 && index > anchorIndex
                ? index - 1
                : index;
            final Verse verse = passage.verses[verseIndex];
            // ## THE **SIGNATURE**, AND WHY IT IS TWO BOOLEANS
            //
            // A row's appearance is decided by two things: is it revealed, is
            // it the hot one. **Everything else about it is the passage's**,
            // and the passage does not change under a tap. So those two are
            // the whole of "has this row changed?".
            final bool revealed = index < _revealed.value;
            final bool hot = _hot.value == verse.number;
            final (bool, bool) signature = (revealed, hot);
            if (_verseRowSignatures[verse.number] != signature) {
              _verseRowSignatures[verse.number] = signature;
              _verseRows[verse.number] = _verseRow(
                context: context,
                verse: verse,
                key: ValueKey<int>(verse.number),
                revealed: revealed,
                hot: hot,
              );
            }
            // **The SAME instance**, and that is the whole point: an identical
            // widget is one the framework does not rebuild.
            return _verseRows[verse.number]!;
          },
        );
      },
    );
  }

  /// One verse's row, built for the state the signature names.
  Widget _verseRow({
    required BuildContext context,
    required Verse verse,
    required Key key,
    required bool revealed,
    required bool hot,
  }) {
    return GestureDetector(
      // `:1385-1386` — tapping a verse makes it the selected one and
      // removes `.hot` from every other. **The sheet itself is not built**:
      // `openSheet` opens a bottom sheet the redesign's reader route does
      // not contain a trigger for beyond the verse itself, and Phase 7's
      // ritual step is where it belongs. What this port keeps is the
      // selection, which is the state a sheet would read.
      onTap: () => _hot.value = verse.number,
      behavior: HitTestBehavior.opaque,
      child: VerseLine(
        key: key,
        number: verse.number,
        // **`Verse.text`, NOT `displayText`** — recorded decision 51, and
        // the Arabic arm's typography gate is what caught this page getting
        // it wrong: `displayText` is the *preview* projection
        // (`textClean ?? text`), so the sanctuary was rendering every verse
        // with its diacritics stripped, and the gate reported the fixture's
        // diacritised `text` as a declared-but-unrendered run while the tree
        // held the cleaned one. The reading screen shows scripture whole.
        text: verse.text,
        paint: versePaintFor(
          // The **stagger's** answer, not a scroll position's: the prototype's
          // `.in` class is what the schedule adds (`:1383`), so "revealed" is a
          // question about the schedule and not about where the reader is in
          // the scroll view.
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

/// `eva/redesign.html:1287`'s `focusDelay = 4`, in seconds.
///
/// **Four, and `:683`'s slider is not it**: that `<input type="range"
/// min="2" max="15" value="4">` has no `oninput` handler anywhere in the file, so
/// the prototype runs on the literal and the slider is an unwired intent. Task 5.7
/// wires the range and this is the default it starts from.
const Duration focusIdleDelay = Duration(seconds: 4);

/// `eva/redesign.html:176`'s `opacity: .2` for the three dimmed surfaces.
const double chromeDimOpacity = 0.2;

/// `eva/redesign.html:176`'s `transition: opacity .9s var(--e-out)`.
const Duration focusDimTransition = Duration(milliseconds: 900);
