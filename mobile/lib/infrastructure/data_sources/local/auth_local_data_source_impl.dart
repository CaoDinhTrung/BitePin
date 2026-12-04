import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/core/exceptions/app_exception.dart';
import '../../../domain/entities/auth_tokens_entity.dart';
import '../../../domain/value_objects/user_role.dart';
import 'i_auth_local_data_source.dart';

@LazySingleton(as: IAuthLocalDataSource)
class AuthLocalDataSourceImpl implements IAuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._secureStorage);

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _expiredAtKey = 'expired_at';
  static const String _userRoleKey = 'user_role';

  final FlutterSecureStorage _secureStorage;

  @override
  Future<void> saveSession({
    required AuthTokens tokens,
    required UserRole role,
  }) async {
    try {
      await _secureStorage.write(
        key: _accessTokenKey,
        value: tokens.accessToken,
      );
      await _secureStorage.write(
        key: _refreshTokenKey,
        value: tokens.refreshToken,
      );
      final DateTime? expiredAt = tokens.expiredAt;
      if (expiredAt == null) {
        await _secureStorage.delete(key: _expiredAtKey);
      } else {
        await _secureStorage.write(
          key: _expiredAtKey,
          value: expiredAt.toIso8601String(),
        );
      }
      await _secureStorage.write(key: _userRoleKey, value: role.name);
    } on PlatformException catch (exception) {
      throw CacheException(exception.message ?? 'Could not save auth session.');
    }
  }

  @override
  Future<String?> readAccessToken() => _read(_accessTokenKey);

  @override
  Future<String?> readRefreshToken() => _read(_refreshTokenKey);

  @override
  Future<void> clearSession() async {
    try {
      await _secureStorage.delete(key: _accessTokenKey);
      await _secureStorage.delete(key: _refreshTokenKey);
      await _secureStorage.delete(key: _expiredAtKey);
      await _secureStorage.delete(key: _userRoleKey);
    } on PlatformException catch (exception) {
      throw CacheException(exception.message ?? 'Could not clear auth session.');
    }
  }

  Future<String?> _read(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } on PlatformException catch (exception) {
      throw CacheException(exception.message ?? 'Could not read auth session.');
    }
  }
}
