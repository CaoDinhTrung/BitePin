import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/badge_entity.dart';
import '../../../domain/entities/profile_entity.dart';
import '../../../domain/value_objects/user_role.dart';
import '../../dtos/badge_dto.dart';
import '../../dtos/profile_dto.dart';
import '../../services/profile_api_service.dart';
import 'i_profile_remote_data_source.dart';

@LazySingleton(as: IProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements IProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._api);
  final ProfileApiService _api;

  @override
  Future<Profile> getProfile() async =>
      _withBadges(_mapData(await _api.getProfile()));

  @override
  Future<Profile> updateProfile({
    String? fullName,
    String? avatarUrl,
    String? coverUrl,
  }) async {
    final request = ProfileDto(
      Profile(
        id: '',
        email: '',
        fullName: '',
        role: UserRole.customer,
        avatarUrl: '',
        coverUrl: '',
        stores: const [],
        badges: const [],
      ),
    ).updateJson(fullName: fullName, avatarUrl: avatarUrl, coverUrl: coverUrl);
    return _withBadges(_mapData(await _api.updateProfile(request)));
  }

  Future<Profile> _withBadges(Map<String, dynamic> json) async {
    final role = UserRole.fromApi(json['role'] as String? ?? 'CUSTOMER');
    final badges = role == UserRole.customer
        ? _badgeList(await _api.getBadges())
        : const <Badge>[];
    return ProfileDto.fromJson(json, badges: badges).profile;
  }

  @override
  Future<String> uploadProfileImage({
    required String filePath,
    required String purpose,
  }) async {
    if (purpose != 'avatar' && purpose != 'cover')
      throw const FormatException('Unsupported profile image purpose.');
    final response = await _api.uploadImage(
      purpose,
      await MultipartFile.fromFile(filePath),
    );
    return _mapData(response)['url'] as String;
  }

  List<Badge> _badgeList(Object? response) {
    final data = _envelope(response)['data'];
    if (data is! List)
      throw const FormatException('Badge list response is invalid.');
    return data
        .whereType<Map<String, dynamic>>()
        .map((item) => BadgeDto.fromJson(item).badge)
        .toList();
  }

  Map<String, dynamic> _envelope(Object? response) {
    if (response is! Map<String, dynamic> || response['success'] != true)
      throw const FormatException('Profile API response is invalid.');
    return response;
  }

  Map<String, dynamic> _mapData(Object? response) {
    final data = _envelope(response)['data'];
    if (data is! Map<String, dynamic>)
      throw const FormatException('Profile response data is invalid.');
    return data;
  }
}
