import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/merchant_store.dart';
import '../../domain/i_repositories/merchant_store_repository.dart';

@injectable
class ListMerchantStoresUseCase {
  const ListMerchantStoresUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<List<MerchantStore>> call() => _repository.list();
}

@injectable
class CreateMerchantStoreUseCase {
  const CreateMerchantStoreUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<MerchantStore> call(MerchantStoreInput input) =>
      _repository.create(input);
}

@injectable
class UpdateMerchantStoreUseCase {
  const UpdateMerchantStoreUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<MerchantStore> call(String id, MerchantStoreInput input) =>
      _repository.update(id, input);
}

@injectable
class DeleteMerchantStoreUseCase {
  const DeleteMerchantStoreUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<void> call(String id) => _repository.delete(id);
}

@injectable
class SetMerchantStoreOpenUseCase {
  const SetMerchantStoreOpenUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<MerchantStore> call(String id, bool isOpen) =>
      _repository.setOpen(id, isOpen);
}

@injectable
class ListMerchantStoreCertificatesUseCase {
  const ListMerchantStoreCertificatesUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<List<MerchantCertificate>> call(String storeId) =>
      _repository.listStoreCertificates(storeId);
}

@injectable
class PresignMerchantMediaUseCase {
  const PresignMerchantMediaUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<R2UploadParams> call({
    required String kind,
    required String filename,
    required String contentType,
  }) => _repository.presignR2(
    kind: kind,
    filename: filename,
    contentType: contentType,
  );
}

@injectable
class SignMerchantVideoUseCase {
  const SignMerchantVideoUseCase(this._repository);
  final IMerchantStoreRepository _repository;
  FutureResult<CloudinaryUploadParams> call(String storeId) =>
      _repository.signVideo(storeId);
}
