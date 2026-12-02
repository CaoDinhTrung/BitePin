import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStorage {
  SecureTokenStorage(this._storage);
  final FlutterSecureStorage _storage;
  static const _access = 'bitepin_access_token';
  static const _refresh = 'bitepin_refresh_token';
  static const _role = 'bitepin_role';

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String role,
  }) async {
    await Future.wait([
      _storage.write(key: _access, value: accessToken),
      _storage.write(key: _refresh, value: refreshToken),
      _storage.write(key: _role, value: role),
    ]);
  }

  Future<String?> getAccessToken() => _storage.read(key: _access);
  Future<String?> getRefreshToken() => _storage.read(key: _refresh);
  Future<String?> getRole() => _storage.read(key: _role);
  Future<void> clear() => _storage.deleteAll();
}
