import '../core/either.dart';
import '../core/failures/failure.dart';
import '../entities/profile_entity.dart';

abstract interface class IProfileRepository {
  Future<Either<Failure, Profile>> getProfile();
  Future<Either<Failure, Profile>> updateProfile({
    String? fullName,
    String? avatarUrl,
    String? coverUrl,
  });
  Future<Either<Failure, String>> uploadProfileImage({
    required String filePath,
    required String purpose,
  });
}
