import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_auth_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/core/exceptions/app_exception.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/registration_result_entity.dart';
import '../../domain/value_objects/email_address.dart';
import '../../domain/value_objects/full_name.dart';
import '../../domain/value_objects/password.dart';
import '../../domain/value_objects/user_role.dart';
import '../data_sources/remote/i_auth_remote_data_source.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl implements IAuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final IAuthRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, User?>> restoreSession() =>
      _guard<User?>(_remoteDataSource.restoreSession);

  @override
  Future<Either<Failure, User>> login({
    required EmailAddress email,
    required Password password,
  }) => _guard<User>(() async {
    return _remoteDataSource.login(
      email: email.value,
      password: password.value,
    );
  });

  @override
  Future<Either<Failure, RegistrationResult>> register({
    required EmailAddress email,
    required Password password,
    required FullName fullName,
    required UserRole role,
  }) => _guard<RegistrationResult>(
    () => _remoteDataSource.register(
      email: email.value,
      password: password.value,
      fullName: fullName.value,
      requestedRole: role.apiValue,
    ),
  );

  @override
  Future<Either<Failure, User>> verifyEmail({required String tokenHash}) =>
      _guard<User>(() => _remoteDataSource.verifyEmail(tokenHash: tokenHash));

  @override
  Future<Either<Failure, bool>> resendConfirmationLink({
    required EmailAddress email,
  }) => _guard<bool>(
    () => _remoteDataSource.resendConfirmationLink(email: email.value),
  );

  @override
  Future<Either<Failure, bool>> logout() =>
      _guard<bool>(_remoteDataSource.logout);

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on DioException catch (exception) {
      return Left<Failure, T>(_failureFromDio(exception));
    } on AppException catch (exception) {
      return Left<Failure, T>(_failureFromAppException(exception));
    } on FormatException catch (exception) {
      return Left<Failure, T>(ServerFailure(exception.message));
    }
  }

  Failure _failureFromAppException(AppException exception) {
    if (exception is NetworkException) {
      return NetworkFailure(exception.message);
    }
    if (exception is CacheException) {
      return CacheFailure(exception.message);
    }
    if (exception is UnauthorizedException) {
      return UnauthorizedFailure(exception.message);
    }
    return const ServerFailure('Authentication response is invalid.');
  }

  Failure _failureFromDio(DioException exception) {
    final int? statusCode = exception.response?.statusCode;
    final String code = _errorCode(exception.response?.data);
    switch (code) {
      case 'EMAIL_ALREADY_REGISTERED':
        return const ValidationFailure(
          'Email này đã được đăng ký. Hãy đăng nhập hoặc dùng email khác.',
        );
      case 'INVALID_CREDENTIALS':
        return const UnauthorizedFailure('Email hoặc mật khẩu không đúng.');
      case 'EMAIL_NOT_VERIFIED':
        return const UnauthorizedFailure(
          'Email chưa được xác minh. Hãy mở link trong email trước khi đăng nhập.',
        );
      case 'SESSION_INVALID':
      case 'UNAUTHORIZED':
      case 'REFRESH_TOKEN_INVALID':
        return const UnauthorizedFailure(
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        );
      case 'EMAIL_LINK_INVALID':
        return const ValidationFailure(
          'Link xác minh không hợp lệ hoặc đã hết hạn. Hãy yêu cầu gửi link mới.',
        );
      case 'VALIDATION_ERROR':
        return const ValidationFailure(
          'Thông tin chưa hợp lệ. Vui lòng kiểm tra lại.',
        );
      case 'RATE_LIMITED':
      case 'TOO_MANY_REQUESTS':
        return const ValidationFailure(
          'Bạn thao tác quá nhanh. Vui lòng chờ rồi thử lại.',
        );
      case 'PROFILE_SYNC_FAILED':
        return const ServerFailure(
          'Tài khoản đã được xác thực nhưng hồ sơ chưa đồng bộ. Vui lòng thử lại.',
        );
      case 'AUTH_PROVIDER_UNAVAILABLE':
      case 'AUTH_CONFIGURATION_ERROR':
        return const ServerFailure(
          'Dịch vụ xác thực đang tạm thời không khả dụng. Vui lòng thử lại sau.',
        );
    }
    if (statusCode == null &&
        (exception.type == DioExceptionType.connectionError ||
            exception.type == DioExceptionType.connectionTimeout ||
            exception.type == DioExceptionType.receiveTimeout ||
            exception.type == DioExceptionType.sendTimeout)) {
      return const NetworkFailure(
        'Không thể kết nối máy chủ. Hãy kiểm tra mạng và thử lại.',
      );
    }
    if (statusCode == 400 ||
        statusCode == 403 ||
        statusCode == 409 ||
        statusCode == 422 ||
        statusCode == 429) {
      return const ValidationFailure(
        'Yêu cầu chưa thể xử lý. Vui lòng kiểm tra thông tin và thử lại.',
      );
    }
    return const ServerFailure(
      'Dịch vụ xác thực gặp sự cố. Vui lòng thử lại sau.',
    );
  }

  String _errorCode(Object? data) {
    if (data is! Map<String, dynamic>) return '';
    final Object? code = data['code'];
    if (code is String) return code;
    final Object? error = data['error'];
    if (error is Map<String, dynamic> && error['code'] is String) {
      return error['code'] as String;
    }
    return '';
  }
}
