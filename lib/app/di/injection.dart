import 'package:evangelion/app/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(preferRelativeImports: true, throwOnMissingDependencies: true)
Future<void> configureDependencies() async {
  getIt.init();
}
