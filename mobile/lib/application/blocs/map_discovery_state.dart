import 'package:equatable/equatable.dart';

import '../../domain/entities/store_entity.dart';

class MapDiscoveryState extends Equatable {
  const MapDiscoveryState({
    this.stores = const <Store>[],
    this.selectedStore,
    this.category,
    this.isLoading = false,
    this.failureMessage,
  });

  final List<Store> stores;
  final Store? selectedStore;
  final StoreCategory? category;
  final bool isLoading;
  final String? failureMessage;

  MapDiscoveryState copyWith({
    List<Store>? stores,
    Store? selectedStore,
    bool clearSelectedStore = false,
    StoreCategory? category,
    bool clearCategory = false,
    bool? isLoading,
    String? failureMessage,
    bool clearFailure = false,
  }) => MapDiscoveryState(
    stores: stores ?? this.stores,
    selectedStore: clearSelectedStore ? null : selectedStore ?? this.selectedStore,
    category: clearCategory ? null : category ?? this.category,
    isLoading: isLoading ?? this.isLoading,
    failureMessage: clearFailure ? null : failureMessage ?? this.failureMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    stores,
    selectedStore,
    category,
    isLoading,
    failureMessage,
  ];
}
