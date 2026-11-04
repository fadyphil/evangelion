import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/features/journey/data/datasources/medal_local_data_source.dart';
import 'package:evangelion/features/journey/data/repositories/medal_repository_impl.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';
import 'package:evangelion/features/journey/domain/usecases/get_journey_reader_session.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_history.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_summary.dart';
import 'package:injectable/injectable.dart';

@module
abstract class JourneyModule {
  @lazySingleton
  GetJourneyReaderSession get getJourneyReaderSession =>
      GetJourneyReaderSession(getIt<AuthRepository>());

  @lazySingleton
  LoadJourneyStreakSummary get loadJourneyStreakSummary =>
      LoadJourneyStreakSummary(getIt<StreakRepository>());

  @lazySingleton
  LoadJourneyStreakHistory get loadJourneyStreakHistory =>
      LoadJourneyStreakHistory(getIt<StreakRepository>());

  @lazySingleton
  MedalRepository get medalRepository =>
      MedalRepositoryImpl(getIt<MedalLocalDataSource>());

  @lazySingleton
  MedalLocalDataSource get medalLocalDataSource => MedalLocalDataSource();
}
