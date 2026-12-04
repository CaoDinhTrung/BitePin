import 'package:equatable/equatable.dart';

enum VerifyEmailStatus {
  initial,
  resending,
  verifying,
  verified,
  linkResent,
  failure,
}

class VerifyEmailState extends Equatable {
  const VerifyEmailState({
    this.status = VerifyEmailStatus.initial,
    this.message,
  });

  final VerifyEmailStatus status;
  final String? message;

  VerifyEmailState copyWith({
    VerifyEmailStatus? status,
    String? message,
    bool clearMessage = false,
  }) => VerifyEmailState(
    status: status ?? this.status,
    message: clearMessage ? null : message ?? this.message,
  );

  @override
  List<Object?> get props => <Object?>[status, message];
}
