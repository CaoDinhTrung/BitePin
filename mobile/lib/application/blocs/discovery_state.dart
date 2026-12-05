import 'package:equatable/equatable.dart';

import '../../domain/entities/discovery_post_entity.dart';
import '../../domain/entities/store_entity.dart';

class DiscoveryState extends Equatable {
  const DiscoveryState({
    this.posts = const <DiscoveryPost>[],
    this.nextCursor,
    this.category,
    this.storeId,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isSubmitting = false,
    this.failureMessage,
    this.noticeMessage,
  });
  final List<DiscoveryPost> posts;
  final String? nextCursor;
  final StoreCategory? category;
  final String? storeId;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isSubmitting;
  final String? failureMessage;
  final String? noticeMessage;
  bool get hasMore => nextCursor != null;

  DiscoveryState copyWith({
    List<DiscoveryPost>? posts,
    String? nextCursor,
    bool clearCursor = false,
    StoreCategory? category,
    bool clearCategory = false,
    String? storeId,
    bool clearStore = false,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isSubmitting,
    String? failureMessage,
    bool clearFailure = false,
    String? noticeMessage,
    bool clearNotice = false,
  }) => DiscoveryState(
    posts: posts ?? this.posts,
    nextCursor: clearCursor ? null : nextCursor ?? this.nextCursor,
    category: clearCategory ? null : category ?? this.category,
    storeId: clearStore ? null : storeId ?? this.storeId,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    failureMessage: clearFailure ? null : failureMessage ?? this.failureMessage,
    noticeMessage: clearNotice ? null : noticeMessage ?? this.noticeMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    posts,
    nextCursor,
    category,
    storeId,
    isLoading,
    isLoadingMore,
    isSubmitting,
    failureMessage,
    noticeMessage,
  ];
}
