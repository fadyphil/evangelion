import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/servant/domain/entities/roster_student.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class RosterRow extends StatelessWidget {
  const RosterRow({required this.student, super.key});

  final RosterStudent student;

  static const double nameGap = EvaSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: EvaSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            student.fullName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: arabicAware(
              Theme.of(context).textTheme.titleMedium!,
              direction,
            ).copyWith(color: colors.ink),
          ),
          const SizedBox(height: nameGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _Figure(
                  label: strings.servantReportPoints,
                  value: strings.digits(student.totalPoints),
                ),
              ),
              Expanded(
                child: _Figure(
                  label: strings.servantReportStreak,
                  value: strings.digits(student.currentStreak),
                ),
              ),
              Expanded(
                child: _Figure(
                  label: strings.servantReportProgress,

                  value: student.questionsProgress,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;

  final String value;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: arabicAware(
            Theme.of(context).textTheme.labelSmall!,
            direction,
          ).copyWith(color: colors.ink3),
        ),
        const SizedBox(height: EvaSpacing.xs),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: arabicAware(EvaTypography.monoCaps(colors), direction)
              .copyWith(
                fontSize: 12,
                letterSpacing: 0,
                color: colors.ink,
                fontWeight: FontWeight.w400,
              ),
        ),
      ],
    );
  }
}
