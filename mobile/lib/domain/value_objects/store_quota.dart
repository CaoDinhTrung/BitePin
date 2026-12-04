import 'package:equatable/equatable.dart';

class StoreQuota extends Equatable {
  StoreQuota(this.currentCount) {
    if (currentCount < 0) {
      throw ArgumentError.value(currentCount, 'currentCount');
    }
  }

  static const int maximum = 3;
  final int currentCount;
  bool get canAddStore => currentCount < maximum;

  @override
  List<Object?> get props => <Object?>[currentCount];
}
