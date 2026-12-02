import '../core/failures.dart';
import '../entities/merchant_store.dart';

abstract interface class IMerchantStoreRepository {
  FutureResult<List<MerchantStore>> list();
  FutureResult<MerchantStore> get(String id);
  FutureResult<MerchantStore> create(MerchantStoreInput input);
  FutureResult<MerchantStore> update(String id, MerchantStoreInput input);
  FutureResult<void> delete(String id);
  FutureResult<MerchantStore> setOpen(String id, bool isOpen);
  FutureResult<List<MerchantCertificate>> listStoreCertificates(String storeId);
  FutureResult<R2UploadParams> presignR2({
    required String kind,
    required String filename,
    required String contentType,
  });
  FutureResult<CloudinaryUploadParams> signVideo(String storeId);
}

class R2UploadParams {
  const R2UploadParams({
    required this.uploadUrl,
    required this.objectKey,
    required this.expiresIn,
  });
  final String uploadUrl;
  final String objectKey;
  final int expiresIn;
}

class CloudinaryUploadParams {
  const CloudinaryUploadParams({
    required this.cloudName,
    required this.apiKey,
    required this.timestamp,
    required this.signature,
    required this.folder,
    required this.resourceType,
    required this.eager,
    this.publicId,
  });
  final String cloudName;
  final String apiKey;
  final int timestamp;
  final String signature;
  final String folder;
  final String resourceType;
  final String eager;
  final String? publicId;
}
