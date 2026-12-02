import 'package:injectable/injectable.dart';

import '../../domain/core/failures.dart';
import '../../domain/entities/certificate_moderation.dart';
import '../../domain/i_repositories/admin_moderation_repository.dart';

@injectable
class ListPendingCertificatesUseCase {
  const ListPendingCertificatesUseCase(this._repository);

  final IAdminModerationRepository _repository;

  FutureResult<List<CertificateModeration>> call({
    int limit = 20,
    int offset = 0,
  }) => _repository.listPending(limit: limit, offset: offset);
}

@injectable
class ApproveCertificateUseCase {
  const ApproveCertificateUseCase(this._repository);

  final IAdminModerationRepository _repository;

  FutureResult<CertificateModeration> call(String certificateId) =>
      _repository.approve(certificateId);
}

@injectable
class RejectCertificateUseCase {
  const RejectCertificateUseCase(this._repository);

  final IAdminModerationRepository _repository;

  FutureResult<CertificateModeration> call({
    required String certificateId,
    required String reviewNote,
  }) =>
      _repository.reject(certificateId: certificateId, reviewNote: reviewNote);
}
