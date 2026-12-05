import 'package:equatable/equatable.dart';

import '../value_objects/media_attachment.dart';
import 'store_entity.dart';

class DiscoveryPost extends Equatable {
  const DiscoveryPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.storeId,
    required this.storeName,
    required this.category,
    required this.content,
    required this.media,
    required this.rating,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String storeId;
  final String storeName;
  final StoreCategory category;
  final String content;
  final List<MediaAttachment> media;
  final int rating;
  final DateTime? createdAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    authorId,
    authorName,
    storeId,
    storeName,
    category,
    content,
    media,
    rating,
    createdAt,
  ];
}
