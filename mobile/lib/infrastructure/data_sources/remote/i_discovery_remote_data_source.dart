import '../../../domain/entities/discovery_feed_entity.dart';
import '../../../domain/entities/discovery_post_entity.dart';
import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/media_attachment.dart';

abstract interface class IDiscoveryRemoteDataSource {
  Future<DiscoveryFeed> getFeed({
    String? cursor,
    StoreCategory? category,
    String? storeId,
    int limit = 20,
  });
  Future<DiscoveryPost> createPost({
    required String storeId,
    required String content,
    required List<MediaAttachment> media,
    required int rating,
  });
  Future<MediaAttachment> uploadMedia({
    required String filePath,
    required MediaKind kind,
  });
}
