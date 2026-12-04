import 'package:equatable/equatable.dart';

import '../../domain/entities/store_entity.dart';
import '../../domain/value_objects/store_coordinates.dart';

sealed class MapDiscoveryEvent extends Equatable {
  const MapDiscoveryEvent();
}

final class MapViewportChanged extends MapDiscoveryEvent {
  const MapViewportChanged({required this.southWest, required this.northEast});

  final StoreCoordinates southWest;
  final StoreCoordinates northEast;

  @override
  List<Object?> get props => <Object?>[southWest, northEast];
}

final class MapCategoryChanged extends MapDiscoveryEvent {
  const MapCategoryChanged(this.category);

  final StoreCategory? category;

  @override
  List<Object?> get props => <Object?>[category];
}

final class MapStoreSelected extends MapDiscoveryEvent {
  const MapStoreSelected(this.store);

  final Store store;

  @override
  List<Object?> get props => <Object?>[store];
}

final class MapStoreSelectionCleared extends MapDiscoveryEvent {
  const MapStoreSelectionCleared();

  @override
  List<Object?> get props => const <Object?>[];
}
