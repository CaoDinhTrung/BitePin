import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/core/exceptions/app_exception.dart';
import '../../dtos/auth_session_dto.dart';
import 'i_auth_local_data_source.dart';

@LazySingleton(as: IAuthLocalDataSource)
class AuthLocalDataSourceImpl implements IAuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  static const String _sessionKey = 'bitepin.auth.session.v1';
  final FlutterSecureStorage _storage;

  @override
  Future<AuthSessionDto?> readSession() async {
    try {
      final String? value = await _storage.read(key: _sessionKey);
      if (value == null || value.isEmpty) return null;
      return AuthSessionDto.fromStorage(value);
    } on FormatException {
      await clearSession();
      return null;
    } catch (_) {
      throw const CacheException('Không thể đọc phiên đăng nhập đã lưu.');
    }
  }

  @override
  Future<void> saveSession(AuthSessionDto session) async {
    try {
      await _storage.write(key: _sessionKey, value: session.encode());
    } catch (_) {
      throw const CacheException('Không thể lưu phiên đăng nhập an toàn.');
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _sessionKey);
    } catch (_) {
      throw const CacheException('Không thể xóa phiên đăng nhập đã lưu.');
    }
  }
}
