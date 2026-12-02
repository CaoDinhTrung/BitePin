// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:bitepin_mobile/application/cubits/admin_moderation_cubit.dart'
    as _i117;
import 'package:bitepin_mobile/application/cubits/auth_cubit.dart' as _i591;
import 'package:bitepin_mobile/application/cubits/customer_map_cubit.dart'
    as _i717;
import 'package:bitepin_mobile/application/cubits/merchant_kyc_cubit.dart'
    as _i445;
import 'package:bitepin_mobile/application/cubits/merchant_store_cubit.dart'
    as _i476;
import 'package:bitepin_mobile/application/use_cases/admin_moderation_use_cases.dart'
    as _i1021;
import 'package:bitepin_mobile/application/use_cases/auth_use_cases.dart'
    as _i775;
import 'package:bitepin_mobile/application/use_cases/customer_map_use_cases.dart'
    as _i368;
import 'package:bitepin_mobile/application/use_cases/merchant_kyc_use_case.dart'
    as _i957;
import 'package:bitepin_mobile/application/use_cases/merchant_store_use_cases.dart'
    as _i1002;
import 'package:bitepin_mobile/domain/i_repositories/admin_moderation_repository.dart'
    as _i541;
import 'package:bitepin_mobile/domain/i_repositories/auth_repository.dart'
    as _i531;
import 'package:bitepin_mobile/domain/i_repositories/customer_map_repository.dart'
    as _i330;
import 'package:bitepin_mobile/domain/i_repositories/merchant_store_repository.dart'
    as _i471;
import 'package:bitepin_mobile/infrastructure/core/dio_module.dart' as _i542;
import 'package:bitepin_mobile/infrastructure/data_sources/local/secure_token_storage.dart'
    as _i210;
import 'package:bitepin_mobile/infrastructure/data_sources/remote/customer_map_remote_data_source.dart'
    as _i522;
import 'package:bitepin_mobile/infrastructure/repositories_impl/admin_moderation_repository_impl.dart'
    as _i458;
import 'package:bitepin_mobile/infrastructure/repositories_impl/auth_repository_impl.dart'
    as _i98;
import 'package:bitepin_mobile/infrastructure/repositories_impl/customer_map_repository_impl.dart'
    as _i937;
import 'package:bitepin_mobile/infrastructure/repositories_impl/merchant_kyc_repository_impl.dart'
    as _i1057;
import 'package:bitepin_mobile/infrastructure/repositories_impl/merchant_store_repository_impl.dart'
    as _i172;
import 'package:bitepin_mobile/infrastructure/services/admin_moderation_api_service.dart'
    as _i429;
import 'package:bitepin_mobile/infrastructure/services/auth_api_service.dart'
    as _i580;
import 'package:bitepin_mobile/infrastructure/services/customer_map_api_service.dart'
    as _i562;
import 'package:bitepin_mobile/infrastructure/services/merchant_store_api_service.dart'
    as _i1033;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final infrastructureModule = _$InfrastructureModule();
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => infrastructureModule.provideSecureStorage(),
    );
    gh.lazySingleton<_i210.SecureTokenStorage>(
      () => infrastructureModule.provideTokenStorage(),
    );
    gh.lazySingleton<_i361.Dio>(() => infrastructureModule.provideDio());
    gh.lazySingleton<_i580.AuthApiService>(
      () => infrastructureModule.provideAuthApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1033.MerchantStoreApiService>(
      () =>
          infrastructureModule.provideMerchantStoreApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i562.CustomerMapApiService>(
      () => infrastructureModule.provideCustomerMapApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i429.AdminModerationApiService>(
      () => infrastructureModule.provideAdminModerationApiService(
        gh<_i361.Dio>(),
      ),
    );
    gh.lazySingleton<_i541.IAdminModerationRepository>(
      () => _i458.AdminModerationRepositoryImpl(
        gh<_i429.AdminModerationApiService>(),
      ),
    );
    gh.factory<_i1021.ListPendingCertificatesUseCase>(
      () => _i1021.ListPendingCertificatesUseCase(
        gh<_i541.IAdminModerationRepository>(),
      ),
    );
    gh.factory<_i1021.ApproveCertificateUseCase>(
      () => _i1021.ApproveCertificateUseCase(
        gh<_i541.IAdminModerationRepository>(),
      ),
    );
    gh.factory<_i1021.RejectCertificateUseCase>(
      () => _i1021.RejectCertificateUseCase(
        gh<_i541.IAdminModerationRepository>(),
      ),
    );
    gh.factory<_i117.AdminModerationCubit>(
      () => _i117.AdminModerationCubit(
        gh<_i1021.ListPendingCertificatesUseCase>(),
        gh<_i1021.ApproveCertificateUseCase>(),
        gh<_i1021.RejectCertificateUseCase>(),
      ),
    );
    gh.lazySingleton<_i531.IMerchantKycRepository>(
      () => _i1057.MerchantKycRepositoryImpl(gh<_i580.AuthApiService>()),
    );
    gh.lazySingleton<_i471.IMerchantStoreRepository>(
      () => _i172.MerchantStoreRepositoryImpl(
        gh<_i1033.MerchantStoreApiService>(),
      ),
    );
    gh.lazySingleton<_i531.IAuthRepository>(
      () => _i98.AuthRepositoryImpl(
        gh<_i580.AuthApiService>(),
        gh<_i210.SecureTokenStorage>(),
      ),
    );
    gh.lazySingleton<_i522.CustomerMapRemoteDataSource>(
      () => _i522.CustomerMapRemoteDataSourceImpl(
        gh<_i562.CustomerMapApiService>(),
      ),
    );
    gh.factory<_i1002.ListMerchantStoresUseCase>(
      () => _i1002.ListMerchantStoresUseCase(
        gh<_i471.IMerchantStoreRepository>(),
      ),
    );
    gh.factory<_i1002.CreateMerchantStoreUseCase>(
      () => _i1002.CreateMerchantStoreUseCase(
        gh<_i471.IMerchantStoreRepository>(),
      ),
    );
    gh.factory<_i1002.UpdateMerchantStoreUseCase>(
      () => _i1002.UpdateMerchantStoreUseCase(
        gh<_i471.IMerchantStoreRepository>(),
      ),
    );
    gh.factory<_i1002.DeleteMerchantStoreUseCase>(
      () => _i1002.DeleteMerchantStoreUseCase(
        gh<_i471.IMerchantStoreRepository>(),
      ),
    );
    gh.factory<_i1002.SetMerchantStoreOpenUseCase>(
      () => _i1002.SetMerchantStoreOpenUseCase(
        gh<_i471.IMerchantStoreRepository>(),
      ),
    );
    gh.factory<_i1002.ListMerchantStoreCertificatesUseCase>(
      () => _i1002.ListMerchantStoreCertificatesUseCase(
        gh<_i471.IMerchantStoreRepository>(),
      ),
    );
    gh.factory<_i1002.PresignMerchantMediaUseCase>(
      () => _i1002.PresignMerchantMediaUseCase(
        gh<_i471.IMerchantStoreRepository>(),
      ),
    );
    gh.factory<_i1002.SignMerchantVideoUseCase>(
      () =>
          _i1002.SignMerchantVideoUseCase(gh<_i471.IMerchantStoreRepository>()),
    );
    gh.factory<_i957.SubmitMerchantKycUseCase>(
      () => _i957.SubmitMerchantKycUseCase(gh<_i531.IMerchantKycRepository>()),
    );
    gh.factory<_i445.MerchantKycCubit>(
      () => _i445.MerchantKycCubit(gh<_i957.SubmitMerchantKycUseCase>()),
    );
    gh.lazySingleton<_i330.ICustomerMapRepository>(
      () => _i937.CustomerMapRepositoryImpl(
        gh<_i522.CustomerMapRemoteDataSource>(),
      ),
    );
    gh.factory<_i775.SocialLoginUseCase>(
      () => _i775.SocialLoginUseCase(gh<_i531.IAuthRepository>()),
    );
    gh.factory<_i775.RequestPhoneOtpUseCase>(
      () => _i775.RequestPhoneOtpUseCase(gh<_i531.IAuthRepository>()),
    );
    gh.factory<_i775.VerifyPhoneOtpUseCase>(
      () => _i775.VerifyPhoneOtpUseCase(gh<_i531.IAuthRepository>()),
    );
    gh.factory<_i775.LogoutUseCase>(
      () => _i775.LogoutUseCase(gh<_i531.IAuthRepository>()),
    );
    gh.factory<_i476.MerchantStoreCubit>(
      () => _i476.MerchantStoreCubit(
        gh<_i1002.ListMerchantStoresUseCase>(),
        gh<_i1002.CreateMerchantStoreUseCase>(),
        gh<_i1002.UpdateMerchantStoreUseCase>(),
        gh<_i1002.DeleteMerchantStoreUseCase>(),
        gh<_i1002.SetMerchantStoreOpenUseCase>(),
        gh<_i1002.ListMerchantStoreCertificatesUseCase>(),
      ),
    );
    gh.factory<_i368.GetNearbyCustomerStoresUseCase>(
      () => _i368.GetNearbyCustomerStoresUseCase(
        gh<_i330.ICustomerMapRepository>(),
      ),
    );
    gh.factory<_i368.GetCustomerStoreDetailUseCase>(
      () => _i368.GetCustomerStoreDetailUseCase(
        gh<_i330.ICustomerMapRepository>(),
      ),
    );
    gh.factory<_i591.AuthCubit>(
      () => _i591.AuthCubit(
        gh<_i775.SocialLoginUseCase>(),
        gh<_i775.RequestPhoneOtpUseCase>(),
        gh<_i775.VerifyPhoneOtpUseCase>(),
        gh<_i775.LogoutUseCase>(),
      ),
    );
    gh.factory<_i717.CustomerMapCubit>(
      () => _i717.CustomerMapCubit(
        gh<_i368.GetNearbyCustomerStoresUseCase>(),
        gh<_i368.GetCustomerStoreDetailUseCase>(),
      ),
    );
    return this;
  }
}

class _$InfrastructureModule extends _i542.InfrastructureModule {}
