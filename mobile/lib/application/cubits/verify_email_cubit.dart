import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_auth_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/value_objects/email_address.dart';
import '../../domain/value_objects/otp_code.dart';
import 'verify_email_state.dart';

@injectable
class VerifyEmailCubit extends Cubit<VerifyEmailState> {
  VerifyEmailCubit(this._repository) : super(const VerifyEmailState());

  final IAuthRepository _repository;

  Future<void> verify({required String email, required String code}) async {
    emit(
      state.copyWith(
        status: VerifyEmailStatus.verifying,
        clearMessage: true,
      ),
    );
    try {
      final Either<Failure, bool> result = await _repository.verifyEmail(
        email: EmailAddress(email),
        code: OtpCode(code),
      );
      result.fold(
        (Failure failure) => emit(
          state.copyWith(
            status: VerifyEmailStatus.failure,
            message: failure.message,
          ),
        ),
        (bool verified) => emit(
          state.copyWith(
            status: verified
                ? VerifyEmailStatus.verified
                : VerifyEmailStatus.failure,
            message: verified ? null : 'Email verification was not confirmed.',
          ),
        ),
      );
    } on FormatException catch (exception) {
      emit(
        state.copyWith(
          status: VerifyEmailStatus.failure,
          message: exception.message,
        ),
      );
    }
  }

  Future<void> resend({required String email}) async {
    emit(
      state.copyWith(
        status: VerifyEmailStatus.resending,
        clearMessage: true,
      ),
    );
    try {
      final Either<Failure, bool> result = await _repository.resendOtp(
        email: EmailAddress(email),
      );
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
                ? VerifyEmailStatus.otpResent
                : VerifyEmailStatus.failure,
            message: sent ? null : 'OTP resend was not confirmed.',
          ),
        ),
      );
    } on FormatException catch (exception) {
      emit(
        state.copyWith(
          status: VerifyEmailStatus.failure,
          message: exception.message,
        ),
      );
    }
  }
}
