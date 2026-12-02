import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/merchant_store.dart';
import '../use_cases/merchant_store_use_cases.dart';

sealed class MerchantStoreState {
  const MerchantStoreState();
}

class MerchantStoreInitial extends MerchantStoreState {
  const MerchantStoreInitial();
}

class MerchantStoreLoading extends MerchantStoreState {
  const MerchantStoreLoading();
}

class MerchantStoreListLoaded extends MerchantStoreState {
  const MerchantStoreListLoaded(this.stores);
  final List<MerchantStore> stores;
}

class MerchantStoreSaved extends MerchantStoreState {
  const MerchantStoreSaved(this.store);
  final MerchantStore store;
}

class MerchantStoreDeleted extends MerchantStoreState {
  const MerchantStoreDeleted(this.id);
  final String id;
}

class MerchantStoreCertificatesLoaded extends MerchantStoreState {
  const MerchantStoreCertificatesLoaded(this.storeId, this.certificates);

  final String storeId;
  final List<MerchantCertificate> certificates;
}

class MerchantStoreFailure extends MerchantStoreState {
  const MerchantStoreFailure(this.failure);
  final Failure failure;
}

@injectable
class MerchantStoreCubit extends Cubit<MerchantStoreState> {
  MerchantStoreCubit(
    this._list,
    this._create,
    this._update,
    this._delete,
    this._setOpen,
    this._listCertificates,
  ) : super(const MerchantStoreInitial());

  final ListMerchantStoresUseCase _list;
  final CreateMerchantStoreUseCase _create;
  final UpdateMerchantStoreUseCase _update;
  final DeleteMerchantStoreUseCase _delete;
  final SetMerchantStoreOpenUseCase _setOpen;
  final ListMerchantStoreCertificatesUseCase _listCertificates;
  List<MerchantStore> _stores = const [];

  List<MerchantStore> get stores => _stores;

  Future<void> load() async {
    emit(const MerchantStoreLoading());
    final result = await _list();
    result.fold((failure) => emit(MerchantStoreFailure(failure)), (stores) {
      _stores = stores;
      emit(MerchantStoreListLoaded(stores));
    });
  }

  Future<void> create(MerchantStoreInput input) async {
    emit(const MerchantStoreLoading());
    final result = await _create(input);
    result.fold((failure) => emit(MerchantStoreFailure(failure)), (store) {
      _stores = [..._stores, store];
      emit(MerchantStoreSaved(store));
    });
  }

  Future<void> update(String id, MerchantStoreInput input) async {
    emit(const MerchantStoreLoading());
    final result = await _update(id, input);
    result.fold((failure) => emit(MerchantStoreFailure(failure)), (store) {
      _stores = _stores.map((item) => item.id == id ? store : item).toList();
      emit(MerchantStoreSaved(store));
    });
  }

  Future<void> delete(String id) async {
    emit(const MerchantStoreLoading());
    final result = await _delete(id);
    result.fold((failure) => emit(MerchantStoreFailure(failure)), (_) {
      _stores = _stores.where((item) => item.id != id).toList();
      emit(MerchantStoreDeleted(id));
    });
  }

  Future<void> setOpen(String id, bool isOpen) async {
    final result = await _setOpen(id, isOpen);
    result.fold((failure) => emit(MerchantStoreFailure(failure)), (
      updatedStore,
    ) {
      _stores = _stores
          .map((item) => item.id == id ? updatedStore : item)
          .toList();
      emit(MerchantStoreListLoaded(_stores));
    });
  }

  Future<void> loadCertificates(String storeId) async {
    final result = await _listCertificates(storeId);
    result.fold(
      (failure) => emit(MerchantStoreFailure(failure)),
      (certificates) =>
          emit(MerchantStoreCertificatesLoaded(storeId, certificates)),
    );
  }
}
