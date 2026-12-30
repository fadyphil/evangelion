import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class EvaControlledField extends StatefulWidget {
  const EvaControlledField({
    required this.value,
    required this.onChanged,
    required this.label,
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

  final String value;

  final ValueChanged<String> onChanged;

  final String label;

  final String? hintText;

  final String? errorText;

  final bool obscureText;

  final TextInputType? keyboardType;

  final TextInputAction? textInputAction;

  final ValueChanged<String>? onSubmitted;

  final Widget? trailing;

  final bool showLabel;

  @override
  State<EvaControlledField> createState() => _EvaControlledFieldState();
}

class _EvaControlledFieldState extends State<EvaControlledField> {
  late final TextEditingController _controller;

  String? _lastReported;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.value);
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(EvaControlledField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value == oldWidget.value) return;

    if (widget.value == _lastReported) return;
    _mirror();
  }

  void _onControllerChanged() {
    final String text = _controller.text;
    if (text == widget.value) return;
    _lastReported = text;
    widget.onChanged(text);
  }

  void _mirror() {
    final String value = widget.value;
    if (_controller.text == value) return;
    _controller.text = value;
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EvaTextField(
    label: widget.label,
    controller: _controller,
    hintText: widget.hintText,
    errorText: widget.errorText,
    obscureText: widget.obscureText,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    onSubmitted: widget.onSubmitted,
    trailing: widget.trailing,
    showLabel: widget.showLabel,
  );
}
