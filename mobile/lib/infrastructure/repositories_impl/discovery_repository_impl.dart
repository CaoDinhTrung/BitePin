import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_discovery_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/core/exceptions/app_exception.dart';
import '../../domain/core/failures/failure.dart';
import '../../domain/entities/discovery_feed_entity.dart';
import '../../domain/entities/discovery_post_entity.dart';
import '../../domain/value_objects/media_attachment.dart';
import '../../domain/value_objects/post_content.dart';
import '../../domain/entities/store_entity.dart';
import '../data_sources/remote/i_discovery_remote_data_source.dart';

@LazySingleton(as: IDiscoveryRepository)
class DiscoveryRepositoryImpl implements IDiscoveryRepository {
  const DiscoveryRepositoryImpl(this._remote);
  final IDiscoveryRemoteDataSource _remote;

  @override
  Future<Either<Failure, DiscoveryFeed>> getFeed({
    String? cursor,
    StoreCategory? category,
    String? storeId,
    int limit = 20,
  }) => _guard(
    () => _remote.getFeed(
      cursor: cursor,
      category: category,
      storeId: storeId,
      limit: limit,
    ),
  );

  @override
  Future<Either<Failure, DiscoveryPost>> createPost({
    required String storeId,
    required PostContent content,
    required List<MediaAttachment> media,
    required int rating,
  }) {
    if (media.isEmpty ||
        media.length > 10 ||
        media.map((item) => item.kind).toSet().length > 1 ||
        rating < 1 ||
        rating > 5) {
      return Future.value(
        Left<Failure, DiscoveryPost>(
          const ValidationFailure(
            'A post needs 1 to 10 attachments of one media type and a rating from 1 to 5.',
          ),
        ),
      );
    }
    return _guard(
      () => _remote.createPost(
        storeId: storeId,
        content: content.value,
        media: media,
        rating: rating,
      ),
    );
  }

  @override
  Future<Either<Failure, MediaAttachment>> uploadMedia({
    required String filePath,
    required MediaKind kind,
  }) => _guard(() => _remote.uploadMedia(filePath: filePath, kind: kind));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final message =
          (error.response?.data is Map<String, dynamic>
                  ? error.response?.data['message']
                  : null)
              as String? ??
          error.message ??
          'Discovery request failed.';
      if (code == 401) return Left<Failure, T>(UnauthorizedFailure(message));
      if (code == 400 || code == 403 || code == 409 || code == 422)
        return Left<Failure, T>(ValidationFailure(message));
      if (code == null && error.type != DioExceptionType.unknown)
        return Left<Failure, T>(NetworkFailure(message));
      return Left<Failure, T>(ServerFailure(message));
    } on AppException catch (error) {
      return Left<Failure, T>(ServerFailure(error.message));
    } on FormatException catch (error) {
      return Left<Failure, T>(ServerFailure(error.message));
    } on PlatformException catch (error) {
      return Left<Failure, T>(
        CacheFailure(error.message ?? 'Media request failed.'),
      );
    }
  }
}
