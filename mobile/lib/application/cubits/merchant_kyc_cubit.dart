import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/auth_session.dart';
import '../use_cases/merchant_kyc_use_case.dart';

sealed class MerchantKycState {
  const MerchantKycState();
}

class MerchantKycInitial extends MerchantKycState {
  const MerchantKycInitial();
}

class MerchantKycLoading extends MerchantKycState {
  const MerchantKycLoading();
}

class MerchantKycSuccess extends MerchantKycState {
  const MerchantKycSuccess(this.profile);
  final MerchantProfileEntity profile;
}

class MerchantKycFailure extends MerchantKycState {
  const MerchantKycFailure(this.failure);
  final Failure failure;
}

@injectable
class MerchantKycCubit extends Cubit<MerchantKycState> {
  MerchantKycCubit(this._submit) : super(const MerchantKycInitial());
  final SubmitMerchantKycUseCase _submit;
  Future<void> submit({
    required String fullName,
    required String gender,
    required String phone,
    required int birthYear,
    required String permanentAddress,
  }) async {
    emit(const MerchantKycLoading());
    final result = await _submit(
      fullName: fullName,
      gender: gender,
      phone: phone,
      birthYear: birthYear,
      permanentAddress: permanentAddress,
    );
    result.fold(
      (failure) => emit(MerchantKycFailure(failure)),
      (profile) => emit(MerchantKycSuccess(profile)),
    );
  }
}
