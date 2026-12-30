import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/presentation/cubit/question_authoring_cubit.dart';
import 'package:evangelion/features/servant/presentation/widgets/question_option_editor.dart';
import 'package:evangelion/features/servant/presentation/widgets/servant_app_bar.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class QuestionAuthoringPage extends StatefulWidget {
  const QuestionAuthoringPage({super.key, this.cubit, this.readingId});

  final QuestionAuthoringCubit? cubit;

  final String? readingId;

  @override
  State<QuestionAuthoringPage> createState() => _QuestionAuthoringPageState();
}

class _QuestionAuthoringPageState extends State<QuestionAuthoringPage> {
  @override
  void initState() {
    super.initState();

    final String routeId = widget.readingId ?? '';
    if (routeId.isEmpty) return;
    final QuestionAuthoringCubit cubit =
        widget.cubit ?? getIt<QuestionAuthoringCubit>();
    cubit.setReadingId(routeId);
  }

  @override
  Widget build(BuildContext context) {
    final QuestionAuthoringCubit? passed = widget.cubit;
    final QuestionAuthoringCubit resolved =
        passed ?? getIt<QuestionAuthoringCubit>();
    return BlocProvider<QuestionAuthoringCubit>.value(
      value: resolved,

      child: BlocBuilder<QuestionAuthoringCubit, QuestionAuthoringState>(
        builder: (BuildContext context, QuestionAuthoringState state) =>
            _Editor(state: state),
      ),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({required this.state});

  final QuestionAuthoringState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final TextDirection direction = Directionality.of(context);
    final QuestionAuthoringCubit cubit = context.read<QuestionAuthoringCubit>();
    final bool busy = state.status == QuestionAuthoringStatus.working;
    final QuestionDraft? draft = state.draft;

    final QuestionType questionType = draft?.type ?? QuestionType.mcq;

    final Map<String, QuestionOption> options =
        draft?.options ?? const <String, QuestionOption>{};

    return NeuralScaffold(
      scrollable: true,

      padding: const EdgeInsets.fromLTRB(
        EvaSpacing.lg,
        ServantAppBar.height,
        EvaSpacing.lg,
        0,
      ),

      overlay: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ServantAppBar(title: strings.servantQuestionsTitle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SettingsGroup(
            label: strings.servantTheReadingLabel,
            children: <Widget>[
              EvaControlledField(
                label: strings.servantQuestionsReadingIdLabel,

                value: state.readingId,
                onChanged: cubit.setReadingId,
              ),
              Text(
                strings.servantQuestionsReadingIdNote,
                style: arabicAware(
                  Theme.of(context).textTheme.bodySmall!,
                  direction,
                ).copyWith(color: context.colors.ink2),
              ),
            ],
          ),
          SettingsGroup(
            label: strings.servantQuestionLabel,
            children: <Widget>[
              SegmentedControl<QuestionType>(
                values: QuestionType.values,
                selected: questionType,
                labelOf: (QuestionType type) => switch (type) {
                  QuestionType.mcq => strings.servantQuestionsTypeMcq,
                  QuestionType.trueFalse =>
                    strings.servantQuestionsTypeTrueFalse,
                  QuestionType.shortAnswer =>
                    strings.servantQuestionsTypeShortAnswer,
                },
                labelFamilyOf: (QuestionType type) =>
                    arabicAwareFamily(direction, EvaTypography.uiFamily),
                semanticLabel: strings.servantQuestionsTypeLabel,
                onChanged: cubit.setType,
                wide: true,
              ),
              EvaControlledField(
                label: strings.servantQuestionsPromptArLabel,
                value: draft?.promptAr ?? '',
                onChanged: cubit.setPromptAr,
              ),
              EvaControlledField(
                label: strings.servantQuestionsPromptEnLabel,
                value: draft?.promptEn ?? '',
                onChanged: cubit.setPromptEn,
              ),
              for (final MapEntry<String, QuestionOption> option
                  in options.entries)
                QuestionOptionEditor(
                  key: ValueKey<String>(option.key),
                  letter: option.key,
                  arabicText: option.value.ar,
                  englishText: option.value.en,
                  onChanged: ({required bool arabic, required String text}) =>
                      cubit.setOptionText(
                        option.key,
                        arabic: arabic,
                        text: text,
                      ),
                  onRemove: () => cubit.removeOption(option.key),
                ),
              if (questionType != QuestionType.shortAnswer)
                EvaButton(
                  label: strings.servantQuestionsAddOption,
                  variant: EvaButtonVariant.ghost,
                  onPressed: () => _addOption(cubit, options),
                  labelFamily: arabicAwareFamily(
                    direction,
                    EvaTypography.uiFamily,
                  ),
                ),
              if (questionType == QuestionType.shortAnswer)
                Text(
                  strings.servantQuestionsEmptyOptions,
                  style: arabicAware(
                    Theme.of(context).textTheme.bodySmall!,
                    direction,
                  ).copyWith(color: context.colors.ink2),
                ),
            ],
          ),
          SettingsGroup(
            label: strings.servantAnswerLabel,
            children: <Widget>[
              EvaControlledField(
                label: strings.servantQuestionsCorrectAnswerLabel,
                value: draft?.correctAnswer ?? '',
                onChanged: cubit.setCorrectAnswer,
              ),
              EvaControlledField(
                label: strings.servantQuestionsPointsLabel,
                value: state.pointsText,
                onChanged: cubit.setPointsText,
                keyboardType: TextInputType.number,
              ),
              EvaControlledField(
                label: strings.servantQuestionsOrderLabel,
                value: state.sortOrderText,
                onChanged: cubit.setSortOrderText,
                keyboardType: TextInputType.number,
              ),
            ],
          ),

          const SizedBox(height: EvaSpacing.lg),
          EvaButton(
            label: strings.servantQuestionsDraftButton,
            variant: EvaButtonVariant.secondary,
            onPressed: busy ? null : cubit.requestDraft,
            labelFamily: arabicAwareFamily(direction, EvaTypography.uiFamily),
          ),
          const SizedBox(height: EvaSpacing.md),
          EvaButton(
            label: strings.servantQuestionsCommitButton,
            onPressed: busy ? null : cubit.commit,
            labelFamily: arabicAwareFamily(direction, EvaTypography.uiFamily),
          ),
          if (state.formError case final QuestionAuthoringFormError error)
            _FormError(error: error),
          if (state.commitResult case final CommitResult result)
            _Outcome(message: result.message),
          if (state.failure case final Failure failure)
            ErrorView(
              message: failure.message,
              onRetry: cubit.retry,
              retryLabel: strings.servantQuestionsRetry,
              retryFamily: arabicAwareFamily(direction, EvaTypography.uiFamily),
            ),
        ],
      ),
    );
  }

  void _addOption(
    QuestionAuthoringCubit cubit,
    Map<String, QuestionOption> options,
  ) {
    final Set<String> used = options.keys.toSet();
    for (final String letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('')) {
      if (used.contains(letter)) continue;
      cubit.addOption(letter);
      return;
    }
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.error});

  final QuestionAuthoringFormError error;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    final String message = switch (error) {
      QuestionAuthoringFormError.missingReadingId =>
        strings.servantQuestionsErrorMissingReadingId,
      QuestionAuthoringFormError.emptyPrompt =>
        strings.servantQuestionsErrorEmptyPrompt,
      QuestionAuthoringFormError.emptyCorrectAnswer =>
        strings.servantQuestionsErrorEmptyCorrectAnswer,
      QuestionAuthoringFormError.invalidNumber =>
        strings.servantQuestionsErrorInvalidNumber,
      QuestionAuthoringFormError.draftForAnotherReading =>
        strings.servantQuestionsErrorDraftForAnotherReading,
    };
    return Padding(
      padding: const EdgeInsets.only(top: EvaSpacing.md),
      child: Text(
        message,
        style: arabicAware(
          Theme.of(context).textTheme.bodyMedium!,
          direction,
        ).copyWith(color: colors.errInk),
      ),
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: EvaSpacing.md),
      child: Text(
        message,
        style: arabicAware(
          Theme.of(context).textTheme.bodyMedium!,
          direction,
        ).copyWith(color: colors.ink),
      ),
    );
  }
}
