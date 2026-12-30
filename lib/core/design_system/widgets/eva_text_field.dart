import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

@immutable
class EvaTextFieldStyle {
  const EvaTextFieldStyle({
    required this.background,
    required this.foreground,
    required this.border,
    required this.glow,
  });

  final Color background;

  final Color foreground;

  final Border border;

  final List<BoxShadow> glow;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvaTextFieldStyle &&
          other.background == background &&
          other.foreground == foreground &&
          other.border == border &&
          listEquals(other.glow, glow);

  @override
  int get hashCode =>
      Object.hash(background, foreground, border, Object.hashAll(glow));
}

const double kEvaTextFieldRimWidth = 1;

EvaTextFieldStyle resolveTextFieldStyle({
  required EvaColors colors,
  required bool focused,
  required bool hasError,
  required bool enabled,
}) {
  final bool showRing = focused && enabled;

  final Color fill = !enabled
      ? colors.ink.withValues(alpha: 0.02)
      : focused
      ? colors.ink.withValues(alpha: 0.06)
      : colors.glassFill;
  return EvaTextFieldStyle(
    background: fill,

    foreground: enabled ? colors.ink : colors.ink3,
    border: showRing
        ? evaFocusRingBorder(colors)
        : Border.all(
            color: hasError && enabled ? colors.err : colors.glassBorder,
          ),

    glow: showRing
        ? <BoxShadow>[
            BoxShadow(
              color: colors.ember.withValues(alpha: 0.12),
              spreadRadius: 3,
            ),
          ]
        : const <BoxShadow>[],
  );
}

const double kEvaTextFieldHeight = 52;

const double kEvaTextFieldRadius = EvaRadii.input;

const EdgeInsets kEvaTextFieldPadding = EdgeInsets.only(
  left: EvaSpacing.lg,
  right: 44,
);

const double kEvaTextFieldStackGap = 6;

const double kEvaTextFieldMsgGap = 5;

const double kEvaTextFieldMsgMinHeight = 13;

class EvaTextField extends StatefulWidget {
  const EvaTextField({
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.trailing,
    this.showLabel = true,
    super.key,
  });

  final String label;

  final bool showLabel;

  final String? hintText;

  final TextEditingController controller;

  final String? errorText;

  final bool obscureText;

  final TextInputType? keyboardType;

  final TextInputAction? textInputAction;

  final ValueChanged<String>? onSubmitted;

  final Widget? trailing;

  @override
  State<EvaTextField> createState() => _EvaTextFieldState();
}

class _EvaTextFieldState extends State<EvaTextField> {
  final FocusNode _focus = FocusNode(debugLabel: 'EvaTextField');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool get _hasError =>
      widget.errorText != null && widget.errorText!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    final Widget row = Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            label: widget.label,
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onSubmitted: widget.onSubmitted,

              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),

              style: arabicAware(
                Theme.of(context).textTheme.bodyLarge!,
                Directionality.of(context),
              ).copyWith(color: colors.ink),
              cursorColor: colors.ember,
            ),
          ),
        ),
        if (widget.trailing case final Widget control)
          Padding(
            padding: const EdgeInsets.only(right: EvaSpacing.sm),
            child: IconTheme.merge(
              data: IconThemeData(color: colors.ink2),
              child: control,
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.showLabel) ...<Widget>[
          ExcludeSemantics(
            child: Text(
              widget.label.toUpperCase(),
              style: arabicAware(
                EvaTypography.monoCaps(colors),
                Directionality.of(context),
              ).copyWith(color: colors.ink2, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: kEvaTextFieldStackGap),
        ],
        _FieldShell(
          focusNode: _focus,
          hasError: _hasError,
          radius: kEvaTextFieldRadius,
          child: Padding(
            padding: kEvaTextFieldPadding,

            child: widget.hintText == null
                ? row
                : ValueListenableBuilder<TextEditingValue>(
                    valueListenable: widget.controller,
                    builder:
                        (
                          BuildContext context,
                          TextEditingValue value,
                          Widget? inner,
                        ) => Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            if (value.text.isEmpty)
                              _Placeholder(
                                text: widget.hintText!,
                                colors: colors,
                              ),
                            inner!,
                          ],
                        ),
                    child: row,
                  ),
          ),
        ),

        const SizedBox(height: kEvaTextFieldMsgGap),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kEvaTextFieldMsgMinHeight,
          ),
          child: _hasError
              ? _ErrorText(message: widget.errorText!, colors: colors)
              : null,
        ),
      ],
    );
  }
}

class _FieldShell extends StatelessWidget {
  const _FieldShell({
    required this.focusNode,
    required this.hasError,
    required this.radius,
    required this.child,
  });

  final FocusNode focusNode;
  final bool hasError;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: focusNode,
    builder: (BuildContext context, Widget? inner) {
      final EvaTextFieldStyle style = resolveTextFieldStyle(
        colors: context.colors,
        focused: focusNode.hasFocus,
        hasError: hasError,
        enabled: true,
      );
      return DecoratedBox(
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(radius),
          border: style.border,
          boxShadow: style.glow,
        ),
        child: SizedBox(height: kEvaTextFieldHeight, child: inner),
      );
    },
    child: child,
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.text, required this.colors});

  final String text;

  final EvaColors colors;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: ExcludeSemantics(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.clip,
          softWrap: false,

          style: arabicAware(
            Theme.of(context).textTheme.bodyLarge!,
            Directionality.of(context),
          ).copyWith(color: colors.ink2),
        ),
      ),
    ),
  );
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message, required this.colors});

  final String message;
  final EvaColors colors;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.error_outline, size: EvaSpacing.lg, color: colors.errInk),
        const SizedBox(width: EvaSpacing.xs),
        Expanded(
          child: Text(
            message,
            style: arabicAware(
              Theme.of(context).textTheme.bodySmall!,
              Directionality.of(context),
            ).copyWith(color: colors.errInk),
          ),
        ),
      ],
    ),
  );
}
