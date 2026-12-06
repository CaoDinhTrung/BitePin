import 'package:dio/dio.dart';

import '../../data_sources/local/i_auth_local_data_source.dart';
import '../../dtos/auth_session_dto.dart';
import '../../services/auth_api_service.dart';

class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({
    required this.localDataSource,
    required this.refreshApiService,
    required this.refreshDio,
  });

  static const String _retryAfterRefreshKey = 'retried_after_token_refresh';
  static const Set<String> _publicAuthPaths = <String>{
    '/api/v1/auth/register',
    '/api/v1/auth/login',
    '/api/v1/auth/email/verify',
    '/api/v1/auth/email/resend',
    '/api/v1/auth/session/refresh',
  };

  final IAuthLocalDataSource localDataSource;
  final AuthApiService refreshApiService;
  final Dio refreshDio;
  Future<AuthSessionDto?>? _refreshFuture;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_publicAuthPaths.contains(options.uri.path) &&
        !options.headers.containsKey('Authorization')) {
      final AuthSessionDto? session = await localDataSource.readSession();
      if (session != null) {
        options.headers['Authorization'] = 'Bearer ${session.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra[_retryAfterRefreshKey] == true ||
        _publicAuthPaths.contains(request.uri.path)) {
      handler.next(err);
      return;
    }

    try {
      final AuthSessionDto? storedSession = await localDataSource.readSession();
      if (storedSession == null) {
        handler.next(err);
        return;
      }
      final String? requestToken = _bearerToken(
        request.headers['Authorization'],
      );
      if (requestToken != null && requestToken != storedSession.accessToken) {
        await _retryRequest(request, storedSession.accessToken, handler);
        return;
      }

      final AuthSessionDto? refreshed = await _refreshSession(storedSession);
      if (refreshed == null) {
        handler.next(err);
        return;
      }
      await _retryRequest(request, refreshed.accessToken, handler);
    } on DioException catch (refreshError) {
      handler.next(refreshError);
    } catch (_) {
      handler.next(err);
    }
  }

  Future<void> _retryRequest(
    RequestOptions request,
    String accessToken,
    ErrorInterceptorHandler handler,
  ) async {
    request.headers['Authorization'] = 'Bearer $accessToken';
    request.extra[_retryAfterRefreshKey] = true;
    try {
      handler.resolve(await refreshDio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<AuthSessionDto?> _refreshSession(AuthSessionDto previous) {
    return _refreshFuture ??= _refreshFromGo(previous).whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<AuthSessionDto?> _refreshFromGo(AuthSessionDto previous) async {
    try {
      final Object? response = await refreshApiService.refresh(
        <String, dynamic>{'refresh_token': previous.refreshToken},
      );
      if (response is! Map<String, dynamic> || response['success'] != true) {
        return null;
      }
      final Object? data = response['data'];
      final Object? sessionJson = data is Map<String, dynamic>
          ? data['session']
          : null;
      if (sessionJson is! Map<String, dynamic>) return null;
      final AuthSessionDto refreshed = AuthSessionDto.fromJson(sessionJson);
      await localDataSource.saveSession(refreshed);
      return refreshed;
    } on DioException catch (exception) {
      if (exception.response?.statusCode == 401 ||
          _errorCode(exception.response?.data) == 'REFRESH_TOKEN_INVALID') {
        await localDataSource.clearSession();
      }
      rethrow;
    }
  }

  String? _errorCode(Object? response) {
    if (response is! Map<String, dynamic>) return null;
    final Object? code = response['code'];
    if (code is String) return code;
    final Object? error = response['error'];
    if (error is Map<String, dynamic> && error['code'] is String) {
      return error['code'] as String;
    }
    return null;
  }

  String? _bearerToken(Object? authorization) {
    if (authorization is String && authorization.startsWith('Bearer ')) {
      return authorization.substring('Bearer '.length);
    }
    return null;
  }
}
