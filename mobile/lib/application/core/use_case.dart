import '../../domain/core/failures.dart';

abstract class UseCase<ResultType, Params> {
  FutureResult<ResultType> call(Params params);
}

class NoParams {}
