import '../core/failures.dart';
import '../entities/auth_session.dart';

abstract class IAuthRepository {
  FutureResult<AuthSession> socialLogin({
    required String provider,
    required String accessToken,
    required String role,
  });
  FutureResult<void> requestPhoneOtp(String phone);
  FutureResult<AuthSession> verifyPhoneOtp({
    required String phone,
    required String code,
    required String role,
  });
  FutureResult<AuthSession> refresh(String refreshToken);
  FutureResult<void> logout();
}

abstract class IMerchantKycRepository {
  FutureResult<MerchantProfileEntity> submit({
    required String fullName,
    required String gender,
    required String phone,
    required int birthYear,
    required String permanentAddress,
  });
}
