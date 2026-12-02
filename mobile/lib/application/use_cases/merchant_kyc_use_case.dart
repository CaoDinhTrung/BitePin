import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/i_repositories/auth_repository.dart';

@injectable
class SubmitMerchantKycUseCase {
  SubmitMerchantKycUseCase(this._repository);
  final IMerchantKycRepository _repository;
  FutureResult<MerchantProfileEntity> call({
    required String fullName,
    required String gender,
    required String phone,
    required int birthYear,
    required String permanentAddress,
  }) => _repository.submit(
    fullName: fullName,
    gender: gender,
    phone: phone,
    birthYear: birthYear,
    permanentAddress: permanentAddress,
  );
}
