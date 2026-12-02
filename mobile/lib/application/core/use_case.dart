import '../../domain/core/failures.dart';

abstract class UseCase<Type, Params> {
  FutureResult<Type> call(Params params);
}

class NoParams {}
