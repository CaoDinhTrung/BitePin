import 'package:equatable/equatable.dart';

import '../../domain/entities/store_entity.dart';
import '../../domain/value_objects/store_quota.dart';

class MerchantStoreState extends Equatable {
  const MerchantStoreState({
    this.stores = const <Store>[],
    this.isLoading = false,
    this.isSaving = false,
    this.failureMessage,
  });

  final List<Store> stores;
  final bool isLoading;
  final bool isSaving;
  final String? failureMessage;

  int get storeCount => stores.length;
  bool get canAddStore => StoreQuota(storeCount).canAddStore;

  MerchantStoreState copyWith({
    List<Store>? stores,
    bool? isLoading,
    bool? isSaving,
    String? failureMessage,
    bool clearFailure = false,
  }) => MerchantStoreState(
    stores: stores ?? this.stores,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    failureMessage: clearFailure ? null : failureMessage ?? this.failureMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    stores,
    isLoading,
    isSaving,
    failureMessage,
  ];
}
