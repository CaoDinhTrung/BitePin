import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({
    required this._secureStorage,
    required this.refreshDio,
  });

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _retryAfterRefreshKey = 'retried_after_token_refresh';
  static const String _refreshPath = '/api/v1/auth/refresh';

  final FlutterSecureStorage _secureStorage;
  final Dio refreshDio;
  Future<_TokenPair>? _refreshFuture;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? accessToken = await _secureStorage.read(key: _accessTokenKey);
    if (accessToken != null &&
        accessToken.isNotEmpty &&
        !options.headers.containsKey('Authorization')) {
      options.headers['Authorization'] = 'Bearer $accessToken';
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
        request.path == _refreshPath) {
      handler.next(err);
      return;
    }

    final String? currentAccessToken = await _secureStorage.read(
      key: _accessTokenKey,
    );
    final String? requestAccessToken = _bearerToken(
      request.headers['Authorization'],
    );
    if (currentAccessToken != null &&
        requestAccessToken != null &&
        currentAccessToken != requestAccessToken) {
      await _retryRequest(request, currentAccessToken, handler);
      return;
    }

    final String? refreshToken = await _secureStorage.read(
      key: _refreshTokenKey,
    );
    if (refreshToken == null || refreshToken.isEmpty) {
      handler.next(err);
      return;
    }

    late final _TokenPair tokens;
    try {
      tokens = await _refreshTokens(refreshToken);
    } on DioException catch (refreshError) {
      if (refreshError.response?.statusCode == 401) {
        await _clearTokens();
      }
      handler.next(refreshError);
      return;
    } on FormatException catch (formatError) {
      handler.next(
        DioException(
          requestOptions: request,
          message: 'Invalid token refresh response.',
          error: formatError,
        ),
      );
      return;
    }

    await _secureStorage.write(key: _accessTokenKey, value: tokens.access);
    await _secureStorage.write(key: _refreshTokenKey, value: tokens.refresh);

    await _retryRequest(request, tokens.access, handler);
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

  String? _bearerToken(Object? authorization) {
    if (authorization is String && authorization.startsWith('Bearer ')) {
      return authorization.substring('Bearer '.length);
    }
    return null;
  }

  Future<_TokenPair> _refreshTokens(String refreshToken) {
    return _refreshFuture ??= _requestTokenRefresh(
      refreshToken,
    ).whenComplete(() => _refreshFuture = null);
  }

  Future<_TokenPair> _requestTokenRefresh(String refreshToken) async {
    final Response<dynamic> response = await refreshDio.post<dynamic>(
      _refreshPath,
      data: <String, String>{'refresh_token': refreshToken},
    );
    final dynamic data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException(
        'Expected a JSON object in refresh response.',
      );
    }

    final dynamic accessToken = data['access_token'];
    final dynamic rotatedRefreshToken = data['refresh_token'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        rotatedRefreshToken is! String ||
        rotatedRefreshToken.isEmpty) {
      throw const FormatException(
        'Refresh response must contain access_token and refresh_token.',
      );
    }
    return _TokenPair(accessToken, rotatedRefreshToken);
  }

  Future<void> _clearTokens() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
  }
}

class _TokenPair {
  const _TokenPair(this.access, this.refresh);

  final String access;
  final String refresh;
}
