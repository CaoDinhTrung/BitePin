import '../core/failures.dart';
import '../entities/certificate_moderation.dart';

abstract interface class IAdminModerationRepository {
  FutureResult<List<CertificateModeration>> listPending({
    int limit = 20,
    int offset = 0,
  });

  FutureResult<CertificateModeration> approve(String certificateId);

  FutureResult<CertificateModeration> reject({
    required String certificateId,
    required String reviewNote,
  });
}
