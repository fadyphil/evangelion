import 'package:flutter/material.dart';

class ServantColumn extends StatelessWidget {
  const ServantColumn({required this.child, super.key});

  final Widget child;

  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
