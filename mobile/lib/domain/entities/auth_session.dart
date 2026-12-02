class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.role,
    required this.kycCompleted,
  });
  final String accessToken;
  final String refreshToken;
  final String role;
  final bool kycCompleted;
}

class MerchantProfileEntity {
  const MerchantProfileEntity({
    required this.fullName,
    required this.gender,
    required this.birthYear,
  });
  final String fullName;
  final String gender;
  final int birthYear;
}
