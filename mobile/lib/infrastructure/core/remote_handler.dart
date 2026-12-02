import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../domain/core/failures.dart';

mixin RemoteHandlerMixin {
  Future<Either<Failure, T>> handleRemote<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Network request failed';
      if (data is Map && data['message'] is String)
        message = data['message'] as String;
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return Left(NetworkFailure(message));
      }
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
