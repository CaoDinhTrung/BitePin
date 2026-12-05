import '../../domain/entities/discovery_post_entity.dart';
import '../../domain/value_objects/media_attachment.dart';
import '../../domain/entities/store_entity.dart';

class DiscoveryPostDto {
  const DiscoveryPostDto(this.post);

  factory DiscoveryPostDto.fromJson(Map<String, dynamic> json) {
    final urls = json['media_urls'];
    final type = (json['media_type'] as String? ?? '').toLowerCase();
    final parsedUrls = urls is List
        ? urls.whereType<String>().toList()
        : <String>[];
    final media = parsedUrls
        .map(
          (url) => type == 'video'
              ? MediaAttachment.video(url)
              : MediaAttachment.image(url),
        )
        .toList();
    return DiscoveryPostDto(
      DiscoveryPost(
        id: json['id'] as String? ?? '',
        authorId: json['author_id'] as String? ?? '',
        authorName: json['author_name'] as String? ?? 'Thành viên BitePin',
        storeId: json['store_id'] as String? ?? '',
        storeName: json['store_name'] as String? ?? 'Cửa hàng',
        category: StoreCategory.fromApi(json['category'] as String? ?? 'FOOD'),
        content: json['content'] as String? ?? '',
        media: media,
        rating: (json['rating'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      ),
    );
  }

  final DiscoveryPost post;
  Map<String, dynamic> toJson() => <String, dynamic>{
    'store_id': post.storeId,
    'content': post.content,
    'media_type': post.media.any((item) => item.kind == MediaKind.video)
        ? 'VIDEO'
        : 'IMAGE',
    'media_urls': post.media.map((item) => item.url).toList(),
    'rating': post.rating,
  };
}
