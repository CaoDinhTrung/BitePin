import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_discovery_repository.dart';
import '../../domain/entities/discovery_post_entity.dart';
import '../../domain/value_objects/media_attachment.dart';
import '../../domain/value_objects/post_content.dart';
import 'discovery_event.dart';
import 'discovery_state.dart';

@injectable
class DiscoveryBloc extends Bloc<DiscoveryEvent, DiscoveryState> {
  DiscoveryBloc(this._repository) : super(const DiscoveryState()) {
    on<DiscoveryFeedRequested>(_loadFeed);
    on<DiscoveryFiltersChanged>(_changeFilters);
    on<DiscoveryNextPageRequested>(_loadMore);
    on<DiscoveryPostRequested>(_createPost);
  }

  final IDiscoveryRepository _repository;
  int _loadRevision = 0;

  Future<void> _loadFeed(
    DiscoveryFeedRequested event,
    Emitter<DiscoveryState> emit,
  ) async {
    final revision = ++_loadRevision;
    emit(
      state.copyWith(
        isLoading: true,
        clearFailure: true,
        clearNotice: true,
        posts: event.refresh ? const <DiscoveryPost>[] : state.posts,
        clearCursor: event.refresh,
      ),
    );
    final result = await _repository.getFeed(
      category: state.category,
      storeId: state.storeId,
    );
    if (isClosed || revision != _loadRevision) return;
    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, failureMessage: failure.message),
      ),
      (feed) => emit(
        state.copyWith(
          posts: feed.posts,
          nextCursor: feed.nextCursor,
          clearCursor: feed.nextCursor == null,
          isLoading: false,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _changeFilters(
    DiscoveryFiltersChanged event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(
      state.copyWith(
        category: event.category,
        clearCategory: event.clearCategory,
        storeId: event.storeId,
        clearStore: event.clearStore,
        clearCursor: true,
      ),
    );
    add(const DiscoveryFeedRequested(refresh: true));
  }

  Future<void> _loadMore(
    DiscoveryNextPageRequested event,
    Emitter<DiscoveryState> emit,
  ) async {
    final cursor = state.nextCursor;
    final revision = _loadRevision;
    if (cursor == null || state.isLoadingMore || state.isLoading) return;
    emit(state.copyWith(isLoadingMore: true, clearFailure: true));
    final result = await _repository.getFeed(
      cursor: cursor,
      category: state.category,
      storeId: state.storeId,
    );
    if (isClosed || revision != _loadRevision) return;
    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, failureMessage: failure.message),
      ),
      (feed) => emit(
        state.copyWith(
          posts: <DiscoveryPost>[...state.posts, ...feed.posts],
          nextCursor: feed.nextCursor,
          clearCursor: feed.nextCursor == null,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _createPost(
    DiscoveryPostRequested event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(
      state.copyWith(isSubmitting: true, clearFailure: true, clearNotice: true),
    );
    try {
      final content = PostContent(event.content);
      final attachments = <MediaAttachment>[];
      for (final file in event.mediaFiles) {
        final uploaded = await _repository.uploadMedia(
          filePath: file.filePath,
          kind: file.kind,
        );
        final attachment = uploaded.fold(
          (failure) => throw _UploadFailure(failure.message),
          (value) => value,
        );
        attachments.add(attachment);
      }
      final result = await _repository.createPost(
        storeId: event.storeId,
        content: content,
        media: attachments,
        rating: event.rating,
      );
      result.fold(
        (failure) => emit(
          state.copyWith(isSubmitting: false, failureMessage: failure.message),
        ),
        (_) {
          emit(
            state.copyWith(
              isSubmitting: false,
              noticeMessage: 'Đã đăng trải nghiệm.',
              clearFailure: true,
            ),
          );
          add(const DiscoveryFeedRequested(refresh: true));
        },
      );
    } on FormatException catch (error) {
      emit(state.copyWith(isSubmitting: false, failureMessage: error.message));
    } on _UploadFailure catch (error) {
      emit(state.copyWith(isSubmitting: false, failureMessage: error.message));
    }
  }
}

class _UploadFailure implements Exception {
  const _UploadFailure(this.message);
  final String message;
}
