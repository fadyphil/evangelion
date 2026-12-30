import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';
import 'package:evangelion/features/servant/presentation/cubit/schedule_reading_cubit.dart';
import 'package:evangelion/features/servant/presentation/widgets/servant_app_bar.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class ScheduleReadingPage extends StatelessWidget {
  const ScheduleReadingPage({super.key, this.cubit});

  final ScheduleReadingCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final ScheduleReadingCubit? passed = cubit;
    final ScheduleReadingCubit resolved =
        passed ?? getIt<ScheduleReadingCubit>();
    return BlocProvider<ScheduleReadingCubit>.value(
      value: resolved,
      child: BlocConsumer<ScheduleReadingCubit, ScheduleReadingState>(
        listener: (BuildContext context, ScheduleReadingState state) {
          if (state.result != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.result!.message),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state.failure != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure!.message),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (BuildContext context, ScheduleReadingState state) =>
            _ScheduleBody(state: state),
      ),
    );
  }
}

class _ScheduleBody extends StatelessWidget {
  const _ScheduleBody({required this.state});

  final ScheduleReadingState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final TextDirection direction = Directionality.of(context);

    final ScheduleReadingState form = state;
    final bool busy = form.status == ScheduleReadingStatus.submitting;

    final ScheduleReadingCubit cubit = context.read<ScheduleReadingCubit>();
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
          child: ServantAppBar(title: strings.servantScheduleTitle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SettingsGroup(
            label: strings.servantCohortAndDayLabel,
            children: <Widget>[
              EvaControlledField(
                label: strings.servantScheduleGroupIdsLabel,
                hintText: strings.servantScheduleGroupIdsHint,
                value: form.form.groupIdsText,
                onChanged: cubit.setGroupIds,
                keyboardType: TextInputType.number,
                errorText: _errorFor(
                  form,
                  ScheduleReadingField.groupIds,
                  strings,
                ),
              ),
              EvaControlledField(
                label: strings.servantScheduleDateLabel,
                hintText: strings.servantScheduleDateHint,
                value: form.form.scheduledDateText,
                onChanged: cubit.setScheduledDate,
                errorText: _errorFor(form, ScheduleReadingField.date, strings),
                trailing: _ScheduleDatePickerIcon(
                  onPicked: cubit.setScheduledDate,
                  current: form.form.scheduledDateText,
                ),
              ),
            ],
          ),

          SettingsGroup(
            label: strings.servantPassageLabel,
            children: <Widget>[
              EvaControlledField(
                label: strings.servantScheduleBookLabel,
                value: form.form.bookNumberText,
                onChanged: cubit.setBookNumber,
                keyboardType: TextInputType.number,
                errorText: _errorFor(
                  form,
                  ScheduleReadingField.bookNumber,
                  strings,
                ),
              ),
              EvaControlledField(
                label: strings.servantScheduleStartChapterLabel,
                value: form.form.startChapterText,
                onChanged: cubit.setStartChapter,
                keyboardType: TextInputType.number,
                errorText: _errorFor(
                  form,
                  ScheduleReadingField.startChapter,
                  strings,
                ),
              ),
              EvaControlledField(
                label: strings.servantScheduleStartVerseLabel,
                value: form.form.startVerseText,
                onChanged: cubit.setStartVerse,
                keyboardType: TextInputType.number,
                errorText: _errorFor(
                  form,
                  ScheduleReadingField.startVerse,
                  strings,
                ),
              ),
              EvaControlledField(
                label: strings.servantScheduleEndChapterLabel,
                value: form.form.endChapterText,
                onChanged: cubit.setEndChapter,
                keyboardType: TextInputType.number,
                errorText: _errorFor(
                  form,
                  ScheduleReadingField.endChapter,
                  strings,
                ),
              ),
              EvaControlledField(
                label: strings.servantScheduleEndVerseLabel,
                value: form.form.endVerseText,
                onChanged: cubit.setEndVerse,
                keyboardType: TextInputType.number,
                errorText: _errorFor(
                  form,
                  ScheduleReadingField.endVerse,
                  strings,
                ),
              ),
              EvaControlledField(
                label: strings.servantScheduleExcludedLabel,
                hintText: strings.servantScheduleExcludedHint,
                value: form.form.excludedVersesText,
                onChanged: cubit.setExcludedVerses,
                errorText: _errorFor(
                  form,
                  ScheduleReadingField.excludedVerses,
                  strings,
                ),
              ),
            ],
          ),

          SettingsGroup(
            label: strings.servantQuestionLabel,
            children: <Widget>[
              _AiSwitch(
                value: form.form.generateAiQuestions,
                onChanged: (bool generate) =>
                    cubit.setGenerateAiQuestions(generate: generate),
              ),
            ],
          ),

          const SizedBox(height: EvaSpacing.lg),
          EvaButton(
            label: busy
                ? strings.servantScheduleSubmit
                : strings.servantScheduleSubmit,
            onPressed: busy ? null : cubit.submit,
            labelFamily: arabicAwareFamily(direction, EvaTypography.uiFamily),
          ),
          if (busy)
            const Padding(
              padding: EdgeInsets.only(top: EvaSpacing.md),
              child: Center(child: CircularProgressIndicator()),
            ),
          const SizedBox(height: EvaSpacing.lg),
          if (form.result case final ScheduleResult result)
            Container(
              padding: const EdgeInsets.all(EvaSpacing.md),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(EvaRadii.card),
                border: Border.all(
                  color: context.colors.ember.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                result.message,
                style: arabicAware(
                  Theme.of(context).textTheme.bodyMedium!,
                  direction,
                ).copyWith(color: context.colors.ink),
              ),
            ),
          if (form.failure case final Failure failure)
            Padding(
              padding: const EdgeInsets.only(top: EvaSpacing.md),
              child: ErrorView(
                message: failure.message,
                onRetry: cubit.retry,
                retryLabel: strings.servantScheduleRetry,
                retryFamily: arabicAwareFamily(
                  direction,
                  EvaTypography.uiFamily,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String? _errorFor(
    ScheduleReadingState state,
    ScheduleReadingField field,
    AppLocalizations strings,
  ) {
    if (state.formField != field) return null;
    return switch (state.formError) {
      ScheduleReadingFormError.emptyGroupIds =>
        strings.servantScheduleErrorEmptyGroupIds,
      ScheduleReadingFormError.invalidNumber =>
        strings.servantScheduleErrorInvalidNumber,
      ScheduleReadingFormError.invalidDate =>
        strings.servantScheduleErrorInvalidDate,
      ScheduleReadingFormError.invalidExcludedVerse =>
        strings.servantScheduleErrorInvalidExcludedVerse,
      ScheduleReadingFormError.reversedRange =>
        strings.servantScheduleErrorReversedRange,
      null => null,
    };
  }
}

class _ScheduleDatePickerIcon extends StatelessWidget {
  const _ScheduleDatePickerIcon({
    required this.onPicked,
    required this.current,
  });

  final ValueChanged<String> onPicked;
  final String current;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.calendar_today_outlined),
    onPressed: () => _pick(context),
  );

  Future<void> _pick(BuildContext context) async {
    final DateTime initial = _initialDate();
    final DateTime now = DateTime.now();
    final DateTime? picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        final EvaColors colors = context.colors;
        DateTime selected = initial;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            margin: const EdgeInsets.all(EvaSpacing.lg),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(EvaRadii.glassForm),
              border: Border.all(color: colors.ember.withValues(alpha: 0.4)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(EvaSpacing.lg),
                  child: Text(
                    AppLocalizations.of(context)!.servantScheduleDateLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                CalendarDatePicker(
                  initialDate: initial,
                  firstDate: DateTime(now.year - 5),
                  lastDate: DateTime(now.year + 5),
                  onDateChanged: (DateTime date) => selected = date,
                ),
                Padding(
                  padding: const EdgeInsets.all(EvaSpacing.lg),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: EvaButton(
                          label: MaterialLocalizations.of(context)
                              .cancelButtonLabel,
                          labelFamily: arabicAwareFamily(
                            Directionality.of(context),
                            EvaTypography.uiFamily,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: EvaSpacing.md),
                      Expanded(
                        child: EvaButton(
                          label: MaterialLocalizations.of(context)
                              .okButtonLabel,
                          labelFamily: arabicAwareFamily(
                            Directionality.of(context),
                            EvaTypography.uiFamily,
                          ),
                          onPressed: () => Navigator.of(context).pop(selected),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    onPicked(_format(picked));
  }

  DateTime _initialDate() => _parse(current) ?? DateTime.now();

  static DateTime? _parse(String text) {
    final RegExp pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!pattern.hasMatch(text)) return null;
    final List<String> parts = text.split('-');
    final int year = int.tryParse(parts[0]) ?? 0;
    final int month = int.tryParse(parts[1]) ?? 0;
    final int day = int.tryParse(parts[2]) ?? 0;
    if (year == 0 || month == 0 || day == 0) return null;
    final DateTime candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }

  static String _format(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class _AiSwitch extends StatelessWidget {
  const _AiSwitch({required this.value, required this.onChanged});

  final bool value;

  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                strings.servantScheduleAiLabel,
                style: arabicAware(
                  Theme.of(context).textTheme.bodyMedium!,
                  direction,
                ).copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(width: EvaSpacing.md),
            EvaToggle(
              value: value,
              onChanged: onChanged,

              labels: EvaToggleLabels(
                on: strings.servantScheduleAiLabel,
                off: strings.servantScheduleAiLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: EvaSpacing.xs),
        Text(
          strings.servantScheduleAiWarning,
          style: arabicAware(
            Theme.of(context).textTheme.bodySmall!,
            direction,
          ).copyWith(color: colors.ink2),
        ),
        const SizedBox(height: EvaSpacing.xs),
        Text(
          strings.servantScheduleUpsertWarning,
          style: arabicAware(
            Theme.of(context).textTheme.bodySmall!,
            direction,
          ).copyWith(color: colors.ink2),
        ),
      ],
    );
  }
}
