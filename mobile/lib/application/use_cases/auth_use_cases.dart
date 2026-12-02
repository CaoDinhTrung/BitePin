import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/i_repositories/auth_repository.dart';

@injectable
class SocialLoginUseCase {
  SocialLoginUseCase(this._repository);
  final IAuthRepository _repository;
  FutureResult<AuthSession> call({
    required String provider,
    required String accessToken,
    required String role,
  }) => _repository.socialLogin(
    provider: provider,
    accessToken: accessToken,
    role: role,
  );
}

@injectable
class RequestPhoneOtpUseCase {
  RequestPhoneOtpUseCase(this._repository);
  final IAuthRepository _repository;
  FutureResult<void> call(String phone) => _repository.requestPhoneOtp(phone);
}

@injectable
class VerifyPhoneOtpUseCase {
  VerifyPhoneOtpUseCase(this._repository);
  final IAuthRepository _repository;
  FutureResult<AuthSession> call({
    required String phone,
    required String code,
    required String role,
  }) => _repository.verifyPhoneOtp(phone: phone, code: code, role: role);
}

@injectable
class LogoutUseCase {
  LogoutUseCase(this._repository);
  final IAuthRepository _repository;
  FutureResult<void> call() => _repository.logout();
}
