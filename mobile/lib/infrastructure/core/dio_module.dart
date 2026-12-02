import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import '../data_sources/local/secure_token_storage.dart';
import '../services/auth_api_service.dart';

@module
abstract class InfrastructureModule {
  @lazySingleton
  FlutterSecureStorage provideSecureStorage() => const FlutterSecureStorage();

  @lazySingleton
  SecureTokenStorage provideTokenStorage() =>
      SecureTokenStorage(provideSecureStorage());

  @lazySingleton
  Dio provideDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'http://10.0.2.2:8080/api/v1',
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await provideTokenStorage().getAccessToken();
          if (token != null && token.isNotEmpty)
            options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
    return dio;
  }

  @lazySingleton
  AuthApiService provideAuthApiService(Dio dio) => AuthApiService(dio);
}
