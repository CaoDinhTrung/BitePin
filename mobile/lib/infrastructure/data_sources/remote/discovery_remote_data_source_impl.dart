import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/discovery_feed_entity.dart';
import '../../../domain/entities/discovery_post_entity.dart';
import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/media_attachment.dart';
import '../../dtos/discovery_post_dto.dart';
import '../../services/discovery_api_service.dart';
import 'i_discovery_remote_data_source.dart';

@LazySingleton(as: IDiscoveryRemoteDataSource)
class DiscoveryRemoteDataSourceImpl implements IDiscoveryRemoteDataSource {
  const DiscoveryRemoteDataSourceImpl(this._api);
  final DiscoveryApiService _api;

  @override
  Future<DiscoveryFeed> getFeed({
    String? cursor,
    StoreCategory? category,
    String? storeId,
    int limit = 20,
  }) async {
    final response = await _api.listPosts(<String, dynamic>{
      'limit': limit,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      if (category != null) 'category': category.apiValue,
      if (storeId != null && storeId.isNotEmpty) 'store_id': storeId,
    });
    final envelope = _envelope(response);
    final data = envelope['data'];
    if (data is! List)
      throw const FormatException('Discovery feed response is invalid.');
    final posts = data
        .whereType<Map<String, dynamic>>()
        .map((item) => DiscoveryPostDto.fromJson(item).post)
        .toList();
    final meta = envelope['meta'];
    final cursorValue = meta is Map<String, dynamic>
        ? meta['next_cursor']
        : null;
    return DiscoveryFeed(
      posts: posts,
      nextCursor: cursorValue is String && cursorValue.isNotEmpty
          ? cursorValue
          : null,
    );
  }

  @override
  Future<DiscoveryPost> createPost({
    required String storeId,
    required String content,
    required List<MediaAttachment> media,
    required int rating,
  }) async {
    final draft = DiscoveryPost(
      id: '',
      authorId: '',
      authorName: '',
      storeId: storeId,
      storeName: '',
      category: StoreCategory.food,
      content: content,
      media: media,
      rating: rating,
      createdAt: null,
    );
    return DiscoveryPostDto.fromJson(
      _mapData(await _api.createPost(DiscoveryPostDto(draft).toJson())),
    ).post;
  }

  @override
  Future<MediaAttachment> uploadMedia({
    required String filePath,
    required MediaKind kind,
  }) async {
    if (kind == MediaKind.image) {
      final response = await _api.uploadImage(
        'discovery',
        await MultipartFile.fromFile(filePath),
      );
      return MediaAttachment.image(_mapData(response)['url'] as String);
    }
    final signature = _mapData(await _api.signVideo());
    final cloudName = signature['cloud_name'] as String?;
    if (cloudName == null || cloudName.isEmpty)
      throw const FormatException('Video upload signature is incomplete.');
    final form = FormData.fromMap(<String, dynamic>{
      'api_key': signature['api_key'],
      'timestamp': signature['timestamp'].toString(),
      'signature': signature['signature'],
      'folder': signature['folder'],
      'public_id': signature['public_id'],
      'eager': signature['transformation'],
      'eager_async': 'true',
      'file': await MultipartFile.fromFile(filePath),
    });
    final uploaded = await Dio().post<Map<String, dynamic>>(
      'https://api.cloudinary.com/v1_1/$cloudName/video/upload',
      data: form,
    );
    final url = uploaded.data?['secure_url'];
    if (url is! String || url.isEmpty)
      throw const FormatException(
        'Cloudinary video upload did not return a URL.',
      );
    return MediaAttachment.video(url);
  }

  Map<String, dynamic> _envelope(Object? response) {
    if (response is! Map<String, dynamic> || response['success'] != true)
      throw const FormatException('Discovery API response is invalid.');
    return response;
  }

  Map<String, dynamic> _mapData(Object? response) {
    final data = _envelope(response)['data'];
    if (data is! Map<String, dynamic>)
      throw const FormatException('Discovery response data is invalid.');
    return data;
  }
}
