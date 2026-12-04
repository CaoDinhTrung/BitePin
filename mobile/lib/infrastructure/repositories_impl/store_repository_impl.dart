import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_store_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/core/exceptions/app_exception.dart';
import '../../domain/core/failures/failure.dart';
import '../../domain/entities/store_entity.dart';
import '../../domain/value_objects/store_coordinates.dart';
import '../../domain/value_objects/store_name.dart';
import '../data_sources/remote/i_store_remote_data_source.dart';

@LazySingleton(as: IStoreRepository)
class StoreRepositoryImpl implements IStoreRepository {
  const StoreRepositoryImpl(this._remote);

  final IStoreRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Store>>> searchByMapBounds({
    required StoreCoordinates southWest,
    required StoreCoordinates northEast,
    StoreCategory? category,
  }) => _guard(() => _remote.searchByMapBounds(
    southWest: southWest,
    northEast: northEast,
    category: category,
  ));

  @override
  Future<Either<Failure, Store>> getStore(String id) =>
      _guard(() => _remote.getStore(id));

  @override
  Future<Either<Failure, List<Store>>> getMerchantStores() =>
      _guard(_remote.getMerchantStores);

  @override
  Future<Either<Failure, Store>> createStore({
    required StoreName name,
    required StoreCategory category,
    required StoreCoordinates coordinates,
    required String address,
    required String thumbnailUrl,
  }) => _guard(() => _remote.createStore(
    name: name.value,
    category: category,
    coordinates: coordinates,
    address: address,
    thumbnailUrl: thumbnailUrl,
  ));

  @override
  Future<Either<Failure, Store>> updateStoreStatus({
    required String id,
    required StoreAvailability status,
  }) => _guard(() => _remote.updateStoreStatus(id, status));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final message = _dioMessage(error);
      if (code == 401) return Left(UnauthorizedFailure(message));
      if (code == 400 || code == 403 || code == 409 || code == 422) {
        return Left(ValidationFailure(message));
      }
      if (code == null && error.type != DioExceptionType.unknown) {
        return Left(NetworkFailure(message));
      }
      return Left(ServerFailure(message));
    } on AppException catch (error) {
      return Left(ServerFailure(error.message));
    } on FormatException catch (error) {
      return Left(ServerFailure(error.message));
    } on PlatformException catch (error) {
      return Left(CacheFailure(error.message ?? 'Platform request failed.'));
    }
  }

  String _dioMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return error.message ?? 'Store request failed.';
  }
}
