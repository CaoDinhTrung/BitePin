import 'package:equatable/equatable.dart';

class PostContent extends Equatable {
  PostContent(String value) : value = value.trim() {
    if (this.value.isEmpty || this.value.runes.length > 2000) {
      throw const FormatException(
        'Post content must contain 1 to 2000 characters.',
      );
    }
  }

  final String value;

  @override
  List<Object?> get props => <Object?>[value];
}
