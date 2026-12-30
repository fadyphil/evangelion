import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:evangelion/features/servant/presentation/cubit/servant_report_cubit.dart';
import 'package:evangelion/features/servant/presentation/widgets/roster_body.dart';
import 'package:evangelion/features/servant/presentation/widgets/roster_row.dart';
import 'package:evangelion/features/servant/presentation/widgets/servant_app_bar.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class ServantReportPage extends StatefulWidget {
  const ServantReportPage({super.key, this.cubit, this.today});

  final ServantReportCubit? cubit;

  final DateTime Function()? today;

  @override
  State<ServantReportPage> createState() => _ServantReportPageState();
}

class _ServantReportPageState extends State<ServantReportPage> {
  @override
  void initState() {
    super.initState();

    final ServantReportCubit cubit =
        widget.cubit ?? getIt<ServantReportCubit>();
    if (cubit.state.dateText.isEmpty) cubit.setDate(_today());
  }

  String _today() {
    final DateTime now = (widget.today ?? DateTime.now)();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ServantReportCubit? passed = widget.cubit;
    final ServantReportCubit resolved = passed ?? getIt<ServantReportCubit>();
    return BlocProvider<ServantReportCubit>.value(
      value: resolved,

      child: BlocBuilder<ServantReportCubit, ServantReportState>(
        builder: (BuildContext context, ServantReportState state) =>
            _ReportBody(state: state),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.state});

  final ServantReportState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final TextDirection direction = Directionality.of(context);

    final ServantReportState form = state;
    final bool busy = form.status == ServantReportStatus.loading;

    final ServantReportCubit cubit = context.read<ServantReportCubit>();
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
          child: ServantAppBar(title: strings.servantReportTitle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SettingsGroup(
            label: strings.servantCohortAndDayLabel,
            children: <Widget>[
              EvaControlledField(
                label: strings.servantReportGroupLabel,
                value: form.groupIdText,
                onChanged: cubit.setGroupId,
                keyboardType: TextInputType.number,
                errorText:
                    form.formError == ServantReportFormError.invalidGroupId
                    ? strings.servantReportInvalidGroup
                    : null,
              ),
              EvaControlledField(
                label: strings.servantReportDateLabel,
                value: form.dateText,
                onChanged: cubit.setDate,

                trailing: _DatePickerIcon(
                  onPicked: cubit.setDate,
                  current: form.dateText,
                ),

                errorText: switch (form.formError) {
                  ServantReportFormError.missingDate =>
                    strings.servantReportMissingDate,
                  ServantReportFormError.invalidDate =>
                    strings.servantReportInvalidDate,
                  ServantReportFormError.invalidGroupId => null,
                  null => null,
                },
              ),
            ],
          ),

          const SizedBox(height: EvaSpacing.lg),
          EvaButton(
            label: strings.servantReportSubmit,

            onPressed: busy ? null : cubit.load,
            labelFamily: arabicAwareFamily(direction, EvaTypography.uiFamily),
          ),
          _RosterArea(state: form),
        ],
      ),
    );
  }
}

class _DatePickerIcon extends StatelessWidget {
  const _DatePickerIcon({required this.onPicked, required this.current});

  final ValueChanged<String> onPicked;

  final String current;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.calendar_today_outlined),

    onPressed: () => _pick(context),
  );

  Future<void> _pick(BuildContext context) async {
    final int year = _initialDate().year;
    final DateTime? picked = await showDatePicker(
      context: context,

      initialDate: _initialDate(),

      firstDate: DateTime(year),
      lastDate: DateTime(year, 12, 31),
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

  static String _format(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class _RosterArea extends StatelessWidget {
  const _RosterArea({required this.state});

  final ServantReportState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final Failure? failure = state.failure;
    if (failure != null) {
      return ErrorView(
        message: failure.message,
        onRetry: () => context.read<ServantReportCubit>().retry(),
        retryLabel: strings.servantReportRetry,
        retryFamily: arabicAwareFamily(
          Directionality.of(context),
          EvaTypography.uiFamily,
        ),
      );
    }

    if (state.status == ServantReportStatus.loading) {
      return EvaSkeleton.content(
        label: strings.servantReportLoading,
        child: const RosterBody(report: RosterBody.skeletonReport),
      );
    }

    final ServantReport? report = state.report;
    if (report == null) return const SizedBox.shrink();
    if (report.students.isEmpty) {
      return EmptyState(
        icon: Icons.group_off,
        title: strings.servantReportEmptyTitle,
        message: strings.servantReportEmptyMessage,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: StatTile(
                value: strings.digits(report.totalStudents),
                label: strings.servantReportTotalStudents,
              ),
            ),
            const SizedBox(width: EvaSpacing.md),
            Expanded(
              child: StatTile(
                value: strings.digits(report.completedCount),
                label: strings.servantReportCompleted,
              ),
            ),
          ],
        ),
        const SizedBox(height: EvaSpacing.md),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: report.students.length,
          separatorBuilder: (BuildContext context, int index) =>
              const HairlineDivider(),
          itemBuilder: (BuildContext context, int index) =>
              RosterRow(student: report.students[index]),
        ),
      ],
    );
  }
}
