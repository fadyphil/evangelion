import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class QuestionOptionEditor extends StatelessWidget {
  const QuestionOptionEditor({
    required this.letter,
    required this.arabicText,
    required this.englishText,
    required this.onChanged,
    this.onRemove,
    super.key,
  });

  final String letter;

  final String arabicText;

  final String englishText;

  final void Function({required bool arabic, required String text}) onChanged;

  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              letter,
              style: EvaTypography.monoCaps(colors).copyWith(
                fontSize: 12,
                letterSpacing: 0,
                color: colors.emberInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (onRemove case final VoidCallback remove)
              TextButton(
                onPressed: remove,
                child: Text(
                  strings.servantQuestionsRemoveOption,
                  style: arabicAware(
                    Theme.of(context).textTheme.labelSmall!,
                    Directionality.of(context),
                  ).copyWith(color: colors.ink2),
                ),
              ),
          ],
        ),
        EvaControlledField(
          label: strings.servantQuestionsOptionArLabel,
          value: arabicText,
          onChanged: (String text) => onChanged(arabic: true, text: text),
        ),
        EvaControlledField(
          label: strings.servantQuestionsOptionEnLabel,
          value: englishText,
          onChanged: (String text) => onChanged(arabic: false, text: text),
        ),
      ],
    );
  }
}
