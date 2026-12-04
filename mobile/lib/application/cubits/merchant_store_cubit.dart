import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/abs_repositories/i_store_repository.dart';
import '../../domain/entities/store_entity.dart';
import '../../domain/value_objects/store_coordinates.dart';
import '../../domain/value_objects/store_name.dart';
import 'merchant_store_state.dart';

class MerchantStoreCubit extends Cubit<MerchantStoreState> {
  MerchantStoreCubit(this._repository) : super(const MerchantStoreState());

  final IStoreRepository _repository;

  Future<void> loadStores() async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _repository.getMerchantStores();
    if (isClosed) return;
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

  Future<bool> createStore({
    required String name,
    required StoreCategory category,
    required StoreCoordinates coordinates,
    required String address,
    String thumbnailUrl = '',
  }) async {
    if (!state.canAddStore) {
      emit(state.copyWith(failureMessage: 'Bạn chỉ có thể quản lý tối đa 3 cửa hàng.'));
      return false;
    }
    emit(state.copyWith(isSaving: true, clearFailure: true));
    final result = await _repository.createStore(
      name: StoreName(name),
      category: category,
      coordinates: coordinates,
      address: address.trim(),
      thumbnailUrl: thumbnailUrl,
    );
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(isSaving: false, failureMessage: failure.message));
        return false;
      },
      (store) {
        emit(state.copyWith(stores: <Store>[...state.stores, store], isSaving: false));
        return true;
      },
    );
  }

  Future<void> updateStatus(String id, StoreAvailability status) async {
    final result = await _repository.updateStoreStatus(id: id, status: status);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(failureMessage: failure.message)),
      (updated) => emit(state.copyWith(
        stores: state.stores
            .map((store) => store.id == id ? updated : store)
            .toList(),
        clearFailure: true,
      )),
    );
  }
}
