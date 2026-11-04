import 'package:dio/dio.dart';
import 'package:evangelion/core/common/app_config.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/core/network/dio_client.dart';
import 'package:evangelion/core/network/interceptors/identity_headers.dart';
import 'package:evangelion/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@module
abstract class CoreModule {
  @lazySingleton
  GetIt get serviceLocator => GetIt.instance;

  @lazySingleton
  @Named('apiBaseUrl')
  String get apiBaseUrl => AppConfig.apiBaseUrl;

  @lazySingleton
  Dio apiClient(@Named('apiBaseUrl') String baseUrl, RoleAccess roleAccess) =>
      buildApiDio(
        baseUrl: baseUrl,
        identity: IdentityHeadersInterceptor(
          userId: kSeedUserId,
          role: () => roleAccess.role.wireValue,
        ),
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
      );

  @lazySingleton
  ApiErrorMapper get apiErrorMapper => const ApiErrorMapper();
}
