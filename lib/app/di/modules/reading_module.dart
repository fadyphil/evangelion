import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/features/reading/domain/usecases/load_scripture.dart';
import 'package:injectable/injectable.dart';

@module
abstract class ReadingModule {
  @lazySingleton
  LoadScripture get loadScripture => LoadScripture(getIt<ReadingRepository>());
}
