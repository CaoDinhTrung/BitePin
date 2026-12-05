import '../../../domain/entities/profile_entity.dart';

abstract interface class IProfileRemoteDataSource {
  Future<Profile> getProfile();
  Future<Profile> updateProfile({
    String? fullName,
    String? avatarUrl,
    String? coverUrl,
  });
  Future<String> uploadProfileImage({
    required String filePath,
    required String purpose,
  });
}
