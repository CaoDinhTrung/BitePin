import 'package:equatable/equatable.dart';

class Password extends Equatable {
  Password(this.value) {
    if (value.length < 8 || value.length > 128) {
      throw const FormatException(
        'Password must contain between 8 and 128 characters.',
      );
    }
  }

  final String value;

  @override
  List<Object?> get props => <Object?>[value];
}
