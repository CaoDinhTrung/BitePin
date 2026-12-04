import '../core/either.dart';
import '../entities/user_entity.dart';
import '../value_objects/email_address.dart';
import '../value_objects/full_name.dart';
import '../value_objects/password.dart';
import '../value_objects/user_role.dart';

abstract interface class IAuthRepository {
  Future<Either<Failure, User?>> restoreSession();

  Future<Either<Failure, User>> login({
    required EmailAddress email,
    required Password password,
  });

  Future<Either<Failure, User>> register({
    required EmailAddress email,
    required Password password,
    required FullName fullName,
    required UserRole role,
  });

  Future<Either<Failure, bool>> resendConfirmationLink({
    required EmailAddress email,
  });

  Future<Either<Failure, bool>> logout();
}
