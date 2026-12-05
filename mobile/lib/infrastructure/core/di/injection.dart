import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/auth_api_service.dart';
import '../../services/store_api_service.dart';
import '../../services/discovery_api_service.dart';
import '../../services/profile_api_service.dart';
import '../interceptors/refresh_token_interceptor.dart';
import 'injection.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
void configureDependencies() => getIt.init();

@module
abstract class RegisterModule {
  @lazySingleton
  SupabaseClient get supabaseClient => Supabase.instance.client;

  @lazySingleton
  PrettyDioLogger get prettyDioLogger => PrettyDioLogger(
    requestHeader: false,
    requestBody: false,
    responseHeader: false,
    responseBody: false,
  );

  @lazySingleton
  AuthApiService authApiService(Dio dio) => AuthApiService(dio);

  @lazySingleton
  StoreApiService storeApiService(Dio dio) => StoreApiService(dio);

  @lazySingleton
  DiscoveryApiService discoveryApiService(Dio dio) => DiscoveryApiService(dio);

  @lazySingleton
  ProfileApiService profileApiService(Dio dio) => ProfileApiService(dio);

  @lazySingleton
  @Named('refreshDio')
  Dio get refreshDio => Dio(BaseOptions(baseUrl: _apiBaseUrl));

  @lazySingleton
  RefreshTokenInterceptor refreshTokenInterceptor(
    SupabaseClient supabaseClient,
    @Named('refreshDio') Dio refreshDio,
  ) =>
      RefreshTokenInterceptor(supabase: supabaseClient, refreshDio: refreshDio);

  @lazySingleton
  Dio dio(
    RefreshTokenInterceptor refreshTokenInterceptor,
    PrettyDioLogger prettyDioLogger,
  ) {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: _apiBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    dio.interceptors.addAll(<Interceptor>[
      refreshTokenInterceptor,
      prettyDioLogger,
    ]);
    return dio;
  }
}

String get _apiBaseUrl {
  final String variableName = kIsWeb ? 'API_BASE_URL_WEB' : 'API_BASE_URL';
  final String? baseUrl = dotenv.env[variableName];
  if (baseUrl == null || baseUrl.trim().isEmpty) {
    throw StateError('$variableName is missing from .env.');
  }
  return baseUrl;
}
