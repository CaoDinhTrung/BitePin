// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:pretty_dio_logger/pretty_dio_logger.dart' as _i528;

import '../../../application/blocs/auth_bloc.dart' as _i807;
import '../../../application/blocs/map_discovery_bloc.dart' as _i331;
import '../../../application/cubits/merchant_store_cubit.dart' as _i608;
import '../../../application/cubits/verify_email_cubit.dart' as _i37;
import '../../../domain/abs_repositories/i_auth_repository.dart' as _i88;
import '../../../domain/abs_repositories/i_store_repository.dart' as _i731;
import '../../data_sources/local/auth_local_data_source_impl.dart' as _i272;
import '../../data_sources/local/i_auth_local_data_source.dart' as _i149;
import '../../data_sources/remote/i_store_remote_data_source.dart' as _i223;
import '../../data_sources/remote/store_remote_data_source_impl.dart' as _i412;
import '../../data_sources/remote/auth_remote_data_source_impl.dart' as _i940;
import '../../data_sources/remote/i_auth_remote_data_source.dart' as _i775;
import '../../repositories_impl/auth_repository_impl.dart' as _i835;
import '../../repositories_impl/store_repository_impl.dart' as _i278;
import '../../services/auth_api_service.dart' as _i620;
import '../../services/store_api_service.dart' as _i7312;
import '../interceptors/refresh_token_interceptor.dart' as _i307;
import 'injection.dart' as _i464;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i528.PrettyDioLogger>(
      () => registerModule.prettyDioLogger,
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.refreshDio,
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i149.IAuthLocalDataSource>(
      () => _i272.AuthLocalDataSourceImpl(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i307.RefreshTokenInterceptor>(
      () => registerModule.refreshTokenInterceptor(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i361.Dio>(instanceName: 'refreshDio'),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.dio(
        gh<_i307.RefreshTokenInterceptor>(),
        gh<_i528.PrettyDioLogger>(),
      ),
    );
    gh.lazySingleton<_i620.AuthApiService>(
      () => registerModule.authApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i7312.StoreApiService>(
      () => registerModule.storeApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i775.IAuthRemoteDataSource>(
      () => _i940.AuthRemoteDataSourceImpl(gh<_i620.AuthApiService>()),
    );
    gh.lazySingleton<_i88.IAuthRepository>(
      () => _i835.AuthRepositoryImpl(
        gh<_i775.IAuthRemoteDataSource>(),
        gh<_i149.IAuthLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i223.IStoreRemoteDataSource>(
      () => _i412.StoreRemoteDataSourceImpl(gh<_i7312.StoreApiService>()),
    );
    gh.lazySingleton<_i731.IStoreRepository>(
      () => _i278.StoreRepositoryImpl(gh<_i223.IStoreRemoteDataSource>()),
    );
    gh.factory<_i807.AuthBloc>(
      () => _i807.AuthBloc(gh<_i88.IAuthRepository>()),
    );
    gh.factory<_i37.VerifyEmailCubit>(
      () => _i37.VerifyEmailCubit(gh<_i88.IAuthRepository>()),
    );
    gh.factory<_i331.MapDiscoveryBloc>(
      () => _i331.MapDiscoveryBloc(gh<_i731.IStoreRepository>()),
    );
    gh.factory<_i608.MerchantStoreCubit>(
      () => _i608.MerchantStoreCubit(gh<_i731.IStoreRepository>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i464.RegisterModule {}
