import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/core/failures.dart';
import '../../domain/entities/customer_map_store.dart';
import '../use_cases/customer_map_use_cases.dart';

class CustomerMapState extends Equatable {
  const CustomerMapState({
    this.stores = const [],
    this.selectedStoreDetail,
    this.isLoadingNearby = false,
    this.isLoadingDetail = false,
    this.failure,
  });

  final List<CustomerMapStoreSummary> stores;
  final CustomerMapStoreDetail? selectedStoreDetail;
  final bool isLoadingNearby;
  final bool isLoadingDetail;
  final Failure? failure;

  CustomerMapState copyWith({
    List<CustomerMapStoreSummary>? stores,
    CustomerMapStoreDetail? selectedStoreDetail,
    bool keepSelectedStoreDetail = true,
    bool? isLoadingNearby,
    bool? isLoadingDetail,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CustomerMapState(
      stores: stores ?? this.stores,
      selectedStoreDetail: keepSelectedStoreDetail
          ? (selectedStoreDetail ?? this.selectedStoreDetail)
          : selectedStoreDetail,
      isLoadingNearby: isLoadingNearby ?? this.isLoadingNearby,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    stores,
    selectedStoreDetail,
    isLoadingNearby,
    isLoadingDetail,
    failure?.message,
  ];
}

@injectable
class CustomerMapCubit extends Cubit<CustomerMapState> {
  CustomerMapCubit(this._getNearby, this._getDetail)
    : super(const CustomerMapState());

  final GetNearbyCustomerStoresUseCase _getNearby;
  final GetCustomerStoreDetailUseCase _getDetail;

  Future<void> loadNearby(CustomerMapFilter filter) async {
    emit(
      state.copyWith(
        isLoadingNearby: true,
        clearFailure: true,
        stores: const [],
      ),
    );
    final result = await _getNearby(filter);
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingNearby: false,
          failure: failure,
          keepSelectedStoreDetail: true,
        ),
      ),
      (stores) => emit(
        state.copyWith(
          stores: stores,
          isLoadingNearby: false,
          clearFailure: true,
          keepSelectedStoreDetail: true,
        ),
      ),
    );
  }

  Future<void> loadDetail(String storeId) async {
    emit(state.copyWith(isLoadingDetail: true, clearFailure: true));
    final result = await _getDetail(storeId);
    result.fold(
      (failure) =>
          emit(state.copyWith(isLoadingDetail: false, failure: failure)),
      (detail) => emit(
        state.copyWith(
          selectedStoreDetail: detail,
          isLoadingDetail: false,
          clearFailure: true,
        ),
      ),
    );
  }

  void clearSelectedStore() {
    emit(
      state.copyWith(selectedStoreDetail: null, keepSelectedStoreDetail: false),
    );
  }
}
