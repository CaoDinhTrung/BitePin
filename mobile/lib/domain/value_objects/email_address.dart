import 'package:equatable/equatable.dart';

class EmailAddress extends Equatable {
  EmailAddress(String value) : value = value.trim().toLowerCase() {
    if (!isValid(value)) {
      throw const FormatException('Email address is invalid.');
    }
  }

  final String value;

  static bool isValid(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());

  @override
  List<Object?> get props => <Object?>[value];
}
