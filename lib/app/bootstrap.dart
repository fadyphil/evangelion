import 'package:evangelion/app/app.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/di/navigation_injection.dart';
import 'package:evangelion/core/design_system/effects/lumen_program.dart';
import 'package:evangelion/core/design_system/motion/eva_animate.dart';
import 'package:flutter/widgets.dart';

Future<void> bootstrapApp({
  required void Function(Widget) run,
  Future<LumenProgram> Function()? loadLumen,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  installPackageDefaults();
  await configureDependencies();
  configureNavigation();
  await _loadLumenProgram(loadLumen ?? LumenProgram.load);
  run(const EvangelionApp());
}

Future<void> _loadLumenProgram(Future<LumenProgram> Function() load) async {
  try {
    await load();
  } on Object catch (error) {
    debugPrint(
      'the LUMEN shader did not load; the ambient falls back to the legacy '
      'background: $error',
    );
  }
}
