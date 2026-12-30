import 'package:dio/dio.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/home/data/datasources/library_catalogue_local_data_source.dart';
import 'package:evangelion/features/home/data/repositories/library_catalogue_repository_impl.dart';
import 'package:evangelion/features/home/domain/library_catalogue_repository.dart';
import 'package:evangelion/features/home/domain/usecases/get_reader_session.dart';
import 'package:evangelion/features/home/domain/usecases/load_last_light.dart';
import 'package:evangelion/features/home/domain/usecases/load_library_catalogue.dart';
import 'package:evangelion/features/home/domain/usecases/load_streak_summary.dart';
import 'package:evangelion/features/home/domain/usecases/load_today_reading.dart';
import 'package:evangelion/features/reading/data/datasources/reading_cache_local_data_source.dart';
import 'package:evangelion/features/reading/data/datasources/reading_remote_data_source.dart';
import 'package:evangelion/features/reading/data/datasources/streak_remote_data_source.dart';
import 'package:evangelion/features/reading/data/mappers/streak_history_mapper.dart';
import 'package:evangelion/features/reading/data/mappers/streak_summary_mapper.dart';
import 'package:evangelion/features/reading/data/mappers/submit_result_mapper.dart';
import 'package:evangelion/features/reading/data/mappers/today_reading_mapper.dart';
import 'package:evangelion/features/reading/data/repositories/cached_reading_repository.dart';
import 'package:evangelion/features/reading/data/repositories/dio_reading_repository.dart';
import 'package:evangelion/features/reading/data/repositories/dio_streak_repository.dart';
import 'package:injectable/injectable.dart';

@module
abstract class HomeModule {
  @lazySingleton
  ReadingRemoteDataSource readingRemoteDataSource(Dio client) =>
      ReadingRemoteDataSource(client);

  @lazySingleton
  StreakRemoteDataSource streakRemoteDataSource(Dio client) =>
      StreakRemoteDataSource(client);

  @lazySingleton
  TodayReadingMapper get todayReadingMapper => const TodayReadingMapper();

  @lazySingleton
  StreakSummaryMapper get streakSummaryMapper => const StreakSummaryMapper();

  @lazySingleton
  StreakHistoryMapper get streakHistoryMapper => const StreakHistoryMapper();

  @lazySingleton
  SubmitResultMapper get submitResultMapper => const SubmitResultMapper();

  @lazySingleton
  ReadingCacheLocalDataSource get readingCacheLocalDataSource =>
      SharedPreferencesReadingCacheLocalDataSource();

  @lazySingleton
  ReadingRepository get readingRepository => CachedReadingRepository(
    DioReadingRepository(
      dataSource: getIt<ReadingRemoteDataSource>(),
      mapper: getIt<TodayReadingMapper>(),
      submits: getIt<SubmitResultMapper>(),
      errors: getIt<ApiErrorMapper>(),
    ),
    localCache: getIt<ReadingCacheLocalDataSource>(),
  );

  @lazySingleton
  StreakRepository get streakRepository => DioStreakRepository(
    dataSource: getIt<StreakRemoteDataSource>(),
    mapper: getIt<StreakSummaryMapper>(),
    historyMapper: getIt<StreakHistoryMapper>(),
    errors: getIt<ApiErrorMapper>(),
  );

  @lazySingleton
  LibraryCatalogueLocalDataSource get libraryCatalogueLocalDataSource =>
      const LibraryCatalogueLocalDataSource();

  @lazySingleton
  LibraryCatalogueRepository get libraryCatalogueRepository =>
      LibraryCatalogueRepositoryImpl(getIt<LibraryCatalogueLocalDataSource>());

  @lazySingleton
  LoadTodayReading get loadTodayReading =>
      LoadTodayReading(getIt<ReadingRepository>());

  @lazySingleton
  LoadStreakSummary get loadStreakSummary =>
      LoadStreakSummary(getIt<StreakRepository>());

  @lazySingleton
  LoadLastLight get loadLastLight => LoadLastLight(getIt<StreakRepository>());

  @lazySingleton
  LoadLibraryCatalogue get loadLibraryCatalogue =>
      LoadLibraryCatalogue(getIt<LibraryCatalogueRepository>());

  @lazySingleton
  GetReaderSession get getReaderSession =>
      GetReaderSession(getIt<AuthRepository>());
}
