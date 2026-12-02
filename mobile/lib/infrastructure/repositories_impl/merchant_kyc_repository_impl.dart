import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/i_repositories/auth_repository.dart';
import '../core/remote_handler.dart';
import '../dtos/merchant_profile_dto.dart';
import '../services/auth_api_service.dart';

@LazySingleton(as: IMerchantKycRepository)
class MerchantKycRepositoryImpl
    with RemoteHandlerMixin
    implements IMerchantKycRepository {
  MerchantKycRepositoryImpl(this._api);
  final AuthApiService _api;

  @override
  FutureResult<MerchantProfileEntity> submit({
    required String fullName,
    required String gender,
    required String phone,
    required int birthYear,
    required String permanentAddress,
  }) => handleRemote(() async {
    final response = await _api.submitKyc({
      'full_name': fullName,
      'gender': gender,
      'phone': phone,
      'birth_year': birthYear,
      'permanent_address': permanentAddress,
    });
    final envelope = Map<String, dynamic>.from(response.response.data as Map);
    final dto = MerchantProfileDto.fromJson(
      Map<String, dynamic>.from(envelope['data'] as Map),
    );
    return dto.toDomain();
  });
}
