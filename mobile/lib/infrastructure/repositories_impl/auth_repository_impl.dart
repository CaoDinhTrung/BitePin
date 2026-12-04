import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_auth_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/core/exceptions/app_exception.dart';
import '../../domain/entities/user_entity.dart';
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
  Future<Either<Failure, User>> register({
    required EmailAddress email,
    required Password password,
    required FullName fullName,
    required UserRole role,
  }) => _guard<User>(
    () => _remoteDataSource.register(
      email: email.value,
      password: password.value,
      fullName: fullName.value,
      role: role,
    ),
  );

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
    return ServerFailure(exception.message);
  }

  Failure _failureFromDio(DioException exception) {
    final int? statusCode = exception.response?.statusCode;
    final String message = _errorMessage(exception);
    if (statusCode == 401) {
      return UnauthorizedFailure(message);
    }
    if (statusCode == 400 ||
        statusCode == 403 ||
        statusCode == 409 ||
        statusCode == 422 ||
        statusCode == 429) {
      return ValidationFailure(message);
    }
    if (statusCode == null &&
        (exception.type == DioExceptionType.connectionError ||
            exception.type == DioExceptionType.connectionTimeout ||
            exception.type == DioExceptionType.receiveTimeout ||
            exception.type == DioExceptionType.sendTimeout)) {
      return NetworkFailure(message);
    }
    return ServerFailure(message);
  }

  String _errorMessage(DioException exception) {
    final Object? data = exception.response?.data;
    if (data is Map<String, dynamic>) {
      final Object? message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return exception.message ?? 'Authentication request failed.';
  }
}
