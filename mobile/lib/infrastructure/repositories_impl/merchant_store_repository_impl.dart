import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/merchant_store.dart';
import '../../domain/i_repositories/merchant_store_repository.dart';
import '../core/remote_handler.dart';
import '../dtos/merchant_store_dto.dart';
import '../services/merchant_store_api_service.dart';

@LazySingleton(as: IMerchantStoreRepository)
class MerchantStoreRepositoryImpl
    with RemoteHandlerMixin
    implements IMerchantStoreRepository {
  MerchantStoreRepositoryImpl(this._api);
  final MerchantStoreApiService _api;

  @override
  FutureResult<List<MerchantStore>> list() => handleApi(
    call: () async => (await _api.listStores()).response.data,
    dataParser: (rawData) {
      final items = rawData as List;
      return items
          .map(
            (item) => MerchantStoreDto.fromJson(
              Map<String, dynamic>.from(item as Map),
            ).toDomain(),
          )
          .toList();
    },
  );

  @override
  FutureResult<MerchantStore> get(String id) => handleApi(
    call: () async => (await _api.getStore(id)).response.data,
    dataParser: (rawData) => MerchantStoreDto.fromJson(
      Map<String, dynamic>.from(rawData as Map),
    ).toDomain(),
  );

  @override
  FutureResult<MerchantStore> create(MerchantStoreInput input) => handleApi(
    call: () async => (await _api.createStore(input.toJson())).response.data,
    dataParser: (rawData) => MerchantStoreDto.fromJson(
      Map<String, dynamic>.from(rawData as Map),
    ).toDomain(),
  );

  @override
  FutureResult<MerchantStore> update(String id, MerchantStoreInput input) =>
      handleApi(
        call: () async =>
            (await _api.updateStore(id, input.toJson())).response.data,
        dataParser: (rawData) => MerchantStoreDto.fromJson(
          Map<String, dynamic>.from(rawData as Map),
        ).toDomain(),
      );

  @override
  FutureResult<void> delete(String id) => handleRemote(() async {
    await _api.deleteStore(id);
  });

  @override
  FutureResult<MerchantStore> setOpen(String id, bool isOpen) => handleApi(
    call: () async =>
        (await _api.setOpen(id, {'is_open': isOpen})).response.data,
    dataParser: (rawData) => MerchantStoreDto.fromJson(
      Map<String, dynamic>.from(rawData as Map),
    ).toDomain(),
  );

  @override
  FutureResult<List<MerchantCertificate>> listStoreCertificates(
    String storeId,
  ) => handleApi(
    call: () async => (await _api.listStoreCertificates(storeId)).response.data,
    dataParser: (rawData) {
      final items = rawData as List;
      return items
          .map(
            (item) => MerchantCertificateDto.fromJson(
              Map<String, dynamic>.from(item as Map),
            ).toDomain(),
          )
          .toList();
    },
  );

  @override
  FutureResult<R2UploadParams> presignR2({
    required String kind,
    required String filename,
    required String contentType,
  }) => handleApi(
    call: () async => (await _api.presignR2({
      'kind': kind,
      'filename': filename,
      'content_type': contentType,
    })).response.data,
    dataParser: (rawData) {
      final dto = R2UploadParamsDto.fromJson(
        Map<String, dynamic>.from(rawData as Map),
      );
      return R2UploadParams(
        uploadUrl: dto.uploadUrl,
        objectKey: dto.objectKey,
        expiresIn: dto.expiresIn,
      );
    },
  );

  @override
  FutureResult<CloudinaryUploadParams> signVideo(String storeId) => handleApi(
    call: () async => (await _api.signVideo(storeId)).response.data,
    dataParser: (rawData) {
      final dto = CloudinaryUploadParamsDto.fromJson(
        Map<String, dynamic>.from(rawData as Map),
      );
      return CloudinaryUploadParams(
        cloudName: dto.cloudName,
        apiKey: dto.apiKey,
        timestamp: dto.timestamp,
        signature: dto.signature,
        folder: dto.folder,
        publicId: dto.publicId,
        resourceType: dto.resourceType,
        eager: dto.eager,
      );
    },
  );
}
