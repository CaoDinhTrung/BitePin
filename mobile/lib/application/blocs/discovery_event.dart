import 'package:equatable/equatable.dart';

import '../../domain/entities/store_entity.dart';
import '../../domain/value_objects/media_attachment.dart';

sealed class DiscoveryEvent extends Equatable {
  const DiscoveryEvent();
  @override
  List<Object?> get props => const <Object?>[];
}

final class DiscoveryFeedRequested extends DiscoveryEvent {
  const DiscoveryFeedRequested({this.refresh = false});
  final bool refresh;
  @override
  List<Object?> get props => <Object?>[refresh];
}

final class DiscoveryFiltersChanged extends DiscoveryEvent {
  const DiscoveryFiltersChanged({
    this.category,
    this.storeId,
    this.clearCategory = false,
    this.clearStore = false,
  });
  final StoreCategory? category;
  final String? storeId;
  final bool clearCategory;
  final bool clearStore;
  @override
  List<Object?> get props => <Object?>[
    category,
    storeId,
    clearCategory,
    clearStore,
  ];
}

final class DiscoveryNextPageRequested extends DiscoveryEvent {
  const DiscoveryNextPageRequested();
}

final class DiscoveryPostRequested extends DiscoveryEvent {
  const DiscoveryPostRequested({
    required this.storeId,
    required this.content,
    required this.rating,
    required this.mediaFiles,
  });
  final String storeId;
  final String content;
  final int rating;
  final List<PendingDiscoveryMedia> mediaFiles;
  @override
  List<Object?> get props => <Object?>[storeId, content, rating, mediaFiles];
}

class PendingDiscoveryMedia extends Equatable {
  const PendingDiscoveryMedia({required this.filePath, required this.kind});
  final String filePath;
  final MediaKind kind;
  @override
  List<Object?> get props => <Object?>[filePath, kind];
}
