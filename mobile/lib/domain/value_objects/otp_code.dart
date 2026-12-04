import 'package:equatable/equatable.dart';

class OtpCode extends Equatable {
  OtpCode(this.value) {
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      throw const FormatException('OTP must contain exactly 6 digits.');
    }
  }

  final String value;

  @override
  List<Object?> get props => <Object?>[value];
}
