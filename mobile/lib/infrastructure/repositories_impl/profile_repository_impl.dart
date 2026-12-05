import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_profile_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/core/exceptions/app_exception.dart';
import '../../domain/core/failures/failure.dart';
import '../../domain/entities/profile_entity.dart';
import '../data_sources/remote/i_profile_remote_data_source.dart';

@LazySingleton(as: IProfileRepository)
class ProfileRepositoryImpl implements IProfileRepository {
  const ProfileRepositoryImpl(this._remote);
  final IProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, Profile>> getProfile() => _guard(_remote.getProfile);

  @override
  Future<Either<Failure, Profile>> updateProfile({
    String? fullName,
    String? avatarUrl,
    String? coverUrl,
  }) => _guard(
    () => _remote.updateProfile(
      fullName: fullName,
      avatarUrl: avatarUrl,
      coverUrl: coverUrl,
    ),
  );

  @override
  Future<Either<Failure, String>> uploadProfileImage({
    required String filePath,
    required String purpose,
  }) => _guard(
    () => _remote.uploadProfileImage(filePath: filePath, purpose: purpose),
  );

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final message =
          (error.response?.data is Map<String, dynamic>
                  ? error.response?.data['message']
                  : null)
              as String? ??
          error.message ??
          'Profile request failed.';
      if (code == 401) return Left<Failure, T>(UnauthorizedFailure(message));
      if (code == 400 || code == 403 || code == 409 || code == 422)
        return Left<Failure, T>(ValidationFailure(message));
      if (code == null && error.type != DioExceptionType.unknown)
        return Left<Failure, T>(NetworkFailure(message));
      return Left<Failure, T>(ServerFailure(message));
    } on AppException catch (error) {
      return Left<Failure, T>(ServerFailure(error.message));
    } on FormatException catch (error) {
      return Left<Failure, T>(ServerFailure(error.message));
    } on PlatformException catch (error) {
      return Left<Failure, T>(
        CacheFailure(error.message ?? 'Profile request failed.'),
      );
    }
  }
}
