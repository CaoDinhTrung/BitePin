import 'package:equatable/equatable.dart';

class StoreName extends Equatable {
  StoreName(String value) : value = value.trim() {
    if (this.value.isEmpty || this.value.runes.length > 150) {
      throw const FormatException('Store name must contain 1 to 150 characters.');
    }
  }

  final String value;

  @override
  List<Object?> get props => <Object?>[value];
}
