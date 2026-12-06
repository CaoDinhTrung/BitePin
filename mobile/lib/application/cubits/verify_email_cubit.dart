import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_auth_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/value_objects/email_address.dart';
import 'verify_email_state.dart';

@injectable
class VerifyEmailCubit extends Cubit<VerifyEmailState> {
  VerifyEmailCubit(this._repository) : super(const VerifyEmailState());

  final IAuthRepository _repository;

  Future<void> confirmationLinkOpened({required String tokenHash}) async {
    if (state.status == VerifyEmailStatus.verifying ||
        state.status == VerifyEmailStatus.verified) {
      return;
    }
    emit(
      state.copyWith(status: VerifyEmailStatus.verifying, clearMessage: true),
    );
    final Either<Failure, User> result = await _repository.verifyEmail(
      tokenHash: tokenHash,
    );
    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: VerifyEmailStatus.failure,
          message: failure.message,
        ),
      ),
      (User user) => emit(
        user.isEmailVerified
            ? state.copyWith(status: VerifyEmailStatus.verified)
            : state.copyWith(
                status: VerifyEmailStatus.failure,
                message:
                    'Không thể xác nhận phiên đăng nhập. Hãy mở link mới nhất hoặc đăng nhập lại.',
              ),
      ),
    );
  }

  Future<void> resendConfirmationLink({required String email}) async {
    emit(
      state.copyWith(status: VerifyEmailStatus.resending, clearMessage: true),
    );
    final Either<Failure, bool> result = await _repository
        .resendConfirmationLink(email: EmailAddress(email));
    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: VerifyEmailStatus.failure,
          message: failure.message,
        ),
      ),
      (bool sent) => emit(
        state.copyWith(
          status: sent
              ? VerifyEmailStatus.linkResent
              : VerifyEmailStatus.failure,
          message: sent ? null : 'Confirmation link could not be resent.',
        ),
      ),
    );
  }
}
