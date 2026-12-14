import 'package:dio/dio.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/repositories/cheer_repository.dart';
import 'package:evangelion/core/domain/repositories/leaderboard_repository.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/leaderboard/data/datasources/cheer_local_data_source.dart';
import 'package:evangelion/features/leaderboard/data/datasources/leaderboard_remote_data_source.dart';
import 'package:evangelion/features/leaderboard/data/mappers/leaderboard_mapper.dart';
import 'package:evangelion/features/leaderboard/data/repositories/dio_leaderboard_repository.dart';
import 'package:evangelion/features/leaderboard/data/repositories/local_cheer_repository.dart';
import 'package:evangelion/features/leaderboard/data/repositories/stub_leaderboard_repository.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/get_board_reader_session.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/load_leaderboard.dart';
import 'package:injectable/injectable.dart';

@module
abstract class LeaderboardModule {
  @lazySingleton
  LeaderboardRepository get leaderboardRepository => useStubLeaderboard
      ? const StubLeaderboardRepository()
      : DioLeaderboardRepository(
          dataSource: LeaderboardRemoteDataSource(getIt<Dio>()),
          mapper: const LeaderboardMapper(),
          errors: const ApiErrorMapper(),
        );

  @lazySingleton
  LoadLeaderboard get loadLeaderboard =>
      LoadLeaderboard(getIt<LeaderboardRepository>());

  @lazySingleton
  CheerLocalDataSource get cheerLocalDataSource => CheerLocalDataSource();

  @lazySingleton
  CheerRepository get cheerRepository =>
      LocalCheerRepository(getIt<CheerLocalDataSource>());

  @lazySingleton
  GetBoardReaderSession get getBoardReaderSession =>
      GetBoardReaderSession(getIt<AuthRepository>());
}

const bool useStubLeaderboard = bool.fromEnvironment('USE_STUB_LEADERBOARD');
