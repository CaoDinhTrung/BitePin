import 'package:equatable/equatable.dart';

class FullName extends Equatable {
  FullName(String value) : value = value.trim() {
    if (this.value.isEmpty || this.value.length > 120) {
      throw const FormatException(
        'Full name must contain between 1 and 120 characters.',
      );
    }
  }

  final String value;

  @override
  List<Object?> get props => <Object?>[value];
}
