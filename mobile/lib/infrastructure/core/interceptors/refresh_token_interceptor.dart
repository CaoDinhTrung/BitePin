import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({required this.supabase, required this.refreshDio});

  static const String _retryAfterRefreshKey = 'retried_after_token_refresh';

  final SupabaseClient supabase;
  final Dio refreshDio;
  Future<String?>? _refreshFuture;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final String? accessToken = supabase.auth.currentSession?.accessToken;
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
        request.extra[_retryAfterRefreshKey] == true) {
      handler.next(err);
      return;
    }

    final String? currentToken = supabase.auth.currentSession?.accessToken;
    final String? requestToken = _bearerToken(request.headers['Authorization']);
    if (currentToken != null &&
        requestToken != null &&
        currentToken != requestToken) {
      await _retryRequest(request, currentToken, handler);
      return;
    }

    try {
      final String? accessToken = await _refreshAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        handler.next(err);
        return;
      }
      await _retryRequest(request, accessToken, handler);
    } on AuthException catch (exception) {
      handler.next(
        DioException(
          requestOptions: request,
          message: exception.message,
          error: exception,
        ),
      );
    } on DioException catch (refreshError) {
      handler.next(refreshError);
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

  String? _bearerToken(Object? authorization) {
    if (authorization is String && authorization.startsWith('Bearer ')) {
      return authorization.substring('Bearer '.length);
    }
    return null;
  }

  Future<String?> _refreshAccessToken() {
    return _refreshFuture ??= _refreshFromSupabase().whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<String?> _refreshFromSupabase() async {
    final AuthResponse response = await supabase.auth.refreshSession();
    return response.session?.accessToken ??
        supabase.auth.currentSession?.accessToken;
  }
}
