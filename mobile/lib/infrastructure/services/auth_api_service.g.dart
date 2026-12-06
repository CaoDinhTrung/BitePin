// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_api_service.dart';

// ignore_for_file: type=lint

class _AuthApiService implements AuthApiService {
  _AuthApiService(this._dio, {this.baseUrl});

  final Dio _dio;
  String? baseUrl;

  @override
  Future<dynamic> register(Map<String, dynamic> body) =>
      _post('/api/v1/auth/register', body);

  @override
  Future<dynamic> login(Map<String, dynamic> body) =>
      _post('/api/v1/auth/login', body);

  @override
  Future<dynamic> verifyEmail(Map<String, dynamic> body) =>
      _post('/api/v1/auth/email/verify', body);

  @override
  Future<dynamic> resendConfirmation(Map<String, dynamic> body) =>
      _post('/api/v1/auth/email/resend', body);

  @override
  Future<dynamic> session() => _post('/api/v1/auth/session');

  @override
  Future<dynamic> refresh(Map<String, dynamic> body) =>
      _post('/api/v1/auth/session/refresh', body);

  @override
  Future<dynamic> logout() => _post('/api/v1/auth/logout');

  Future<dynamic> _post(String path, [Map<String, dynamic>? body]) async {
    final RequestOptions options = Options(method: 'POST')
        .compose(_dio.options, path, data: body)
        .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl));
    final Response<dynamic> result = await _dio.fetch<dynamic>(options);
    return result.data;
  }

  String _combineBaseUrls(String dioBaseUrl, String? baseUrl) {
    if (baseUrl == null || baseUrl.trim().isEmpty) return dioBaseUrl;
    final Uri url = Uri.parse(baseUrl);
    if (url.isAbsolute) return url.toString();
    return Uri.parse(dioBaseUrl).resolveUri(url).toString();
  }
}
