import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../domain/core/failures.dart';
import 'base_response.dart';

mixin RemoteHandlerMixin {
  FutureResult<T> handleRemote<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Network request failed';
      if (data is Map && data['message'] is String) {
        message = data['message'] as String;
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return Left(NetworkFailure(message));
      }
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  FutureResult<T> handleApi<T>({
    required Future<dynamic> Function() call,
    required T Function(dynamic rawData) dataParser,
  }) => handleRemote(() async {
    final envelope = BaseResponse<T>.fromMap(
      await call(),
      dataParser: dataParser,
    );
    return envelope.requireData();
  });

  FutureResult<T> handleLocal<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
