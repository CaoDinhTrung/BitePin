import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/abs_repositories/i_store_repository.dart';
import '../../domain/value_objects/store_coordinates.dart';
import 'map_discovery_event.dart';
import 'map_discovery_state.dart';

class MapDiscoveryBloc extends Bloc<MapDiscoveryEvent, MapDiscoveryState> {
  MapDiscoveryBloc(this._repository) : super(const MapDiscoveryState()) {
    on<MapViewportChanged>(_onViewportChanged);
    on<MapCategoryChanged>(_onCategoryChanged);
    on<MapStoreSelected>(_onStoreSelected);
    on<MapStoreSelectionCleared>((event, emit) {
      _selectionRevision++;
      emit(state.copyWith(clearSelectedStore: true));
    });
  }

  final IStoreRepository _repository;
  StoreCoordinates? _southWest;
  StoreCoordinates? _northEast;
  int _requestRevision = 0;
  int _selectionRevision = 0;

  Future<void> _onStoreSelected(
    MapStoreSelected event,
    Emitter<MapDiscoveryState> emit,
  ) async {
    final revision = ++_selectionRevision;
    emit(state.copyWith(selectedStore: event.store));
    final result = await _repository.getStore(event.store.id);
    if (isClosed || revision != _selectionRevision) return;
    result.fold(
      (_) {},
      (store) => emit(state.copyWith(selectedStore: store)),
    );
  }

  Future<void> _onViewportChanged(
    MapViewportChanged event,
    Emitter<MapDiscoveryState> emit,
  ) async {
    _southWest = event.southWest;
    _northEast = event.northEast;
    await _search(emit, debounce: true);
  }

  Future<void> _onCategoryChanged(
    MapCategoryChanged event,
    Emitter<MapDiscoveryState> emit,
  ) async {
    emit(state.copyWith(
      category: event.category,
      clearCategory: event.category == null,
      clearFailure: true,
    ));
    await _search(emit, debounce: false);
  }

  Future<void> _search(
    Emitter<MapDiscoveryState> emit, {
    required bool debounce,
  }) async {
    final southWest = _southWest;
    final northEast = _northEast;
    if (southWest == null || northEast == null) return;
    final revision = ++_requestRevision;
    emit(state.copyWith(isLoading: true, clearFailure: true));
    if (debounce) await Future<void>.delayed(const Duration(milliseconds: 350));
    if (isClosed || revision != _requestRevision) return;
    final result = await _repository.searchByMapBounds(
      southWest: southWest,
      northEast: northEast,
      category: state.category,
    );
    if (isClosed || revision != _requestRevision) return;
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        failureMessage: failure.message,
      )),
      (stores) => emit(state.copyWith(
        stores: stores,
        isLoading: false,
        clearFailure: true,
      )),
    );
  }
}
