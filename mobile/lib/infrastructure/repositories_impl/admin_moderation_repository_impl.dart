import 'package:injectable/injectable.dart';

import '../../domain/core/failures.dart';
import '../../domain/entities/certificate_moderation.dart';
import '../../domain/i_repositories/admin_moderation_repository.dart';
import '../core/remote_handler.dart';
import '../dtos/certificate_moderation_dto.dart';
import '../services/admin_moderation_api_service.dart';

@LazySingleton(as: IAdminModerationRepository)
class AdminModerationRepositoryImpl
    with RemoteHandlerMixin
    implements IAdminModerationRepository {
  AdminModerationRepositoryImpl(this._apiService);

  final AdminModerationApiService _apiService;

  @override
  FutureResult<List<CertificateModeration>> listPending({
    int limit = 20,
    int offset = 0,
  }) => handleApi(
    call: () async =>
        (await _apiService.listPending(limit, offset)).response.data,
    dataParser: (rawData) {
      final items = rawData as List;
      return items
          .map(
            (item) => CertificateModerationDto.fromJson(
              Map<String, dynamic>.from(item as Map),
            ).toDomain(),
          )
          .toList();
    },
  );

  @override
  FutureResult<CertificateModeration> approve(String certificateId) =>
      handleApi(
        call: () async =>
            (await _apiService.approve(certificateId)).response.data,
        dataParser: (rawData) => CertificateModerationDto.fromJson(
          Map<String, dynamic>.from(rawData as Map),
        ).toDomain(),
      );

  @override
  FutureResult<CertificateModeration> reject({
    required String certificateId,
    required String reviewNote,
  }) => handleApi(
    call: () async => (await _apiService.reject(certificateId, {
      'review_note': reviewNote,
    })).response.data,
    dataParser: (rawData) => CertificateModerationDto.fromJson(
      Map<String, dynamic>.from(rawData as Map),
    ).toDomain(),
  );
}
