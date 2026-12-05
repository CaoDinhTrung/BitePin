import '../core/either.dart';
import '../core/failures/failure.dart';
import '../entities/discovery_feed_entity.dart';
import '../entities/discovery_post_entity.dart';
import '../entities/store_entity.dart';
import '../value_objects/media_attachment.dart';
import '../value_objects/post_content.dart';

abstract interface class IDiscoveryRepository {
  Future<Either<Failure, DiscoveryFeed>> getFeed({
    String? cursor,
    StoreCategory? category,
    String? storeId,
    int limit = 20,
  });

  Future<Either<Failure, DiscoveryPost>> createPost({
    required String storeId,
    required PostContent content,
    required List<MediaAttachment> media,
    required int rating,
  });

  Future<Either<Failure, MediaAttachment>> uploadMedia({
    required String filePath,
    required MediaKind kind,
  });
}
