// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i831;
import 'package:pretty_dio_logger/pretty_dio_logger.dart' as _i528;

import '../../../application/blocs/auth_bloc.dart' as _i807;
import '../../../application/blocs/discovery_bloc.dart' as _i941;
import '../../../application/cubits/profile_cubit.dart' as _i300;
import '../../../application/cubits/verify_email_cubit.dart' as _i37;
import '../../../domain/abs_repositories/i_auth_repository.dart' as _i88;
import '../../../domain/abs_repositories/i_discovery_repository.dart' as _i747;
import '../../../domain/abs_repositories/i_profile_repository.dart' as _i967;
import '../../../domain/abs_repositories/i_store_repository.dart' as _i974;
import '../../data_sources/remote/auth_remote_data_source_impl.dart' as _i940;
import '../../data_sources/local/auth_local_data_source_impl.dart' as _i492;
import '../../data_sources/local/i_auth_local_data_source.dart' as _i691;
import '../../data_sources/remote/discovery_remote_data_source_impl.dart'
    as _i584;
import '../../data_sources/remote/i_auth_remote_data_source.dart' as _i775;
import '../../data_sources/remote/i_discovery_remote_data_source.dart' as _i466;
import '../../data_sources/remote/i_profile_remote_data_source.dart' as _i637;
import '../../data_sources/remote/i_store_remote_data_source.dart' as _i762;
import '../../data_sources/remote/profile_remote_data_source_impl.dart'
    as _i621;
import '../../data_sources/remote/store_remote_data_source_impl.dart' as _i416;
import '../../repositories_impl/auth_repository_impl.dart' as _i835;
import '../../repositories_impl/discovery_repository_impl.dart' as _i848;
import '../../repositories_impl/profile_repository_impl.dart' as _i485;
import '../../repositories_impl/store_repository_impl.dart' as _i308;
import '../../services/auth_api_service.dart' as _i620;
import '../../services/discovery_api_service.dart' as _i389;
import '../../services/profile_api_service.dart' as _i769;
import '../../services/store_api_service.dart' as _i627;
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
    gh.lazySingleton<_i831.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i528.PrettyDioLogger>(
      () => registerModule.prettyDioLogger,
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.refreshDio,
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i620.AuthApiService>(
      () => registerModule.refreshAuthApiService(
        gh<_i361.Dio>(instanceName: 'refreshDio'),
      ),
      instanceName: 'refreshAuthApiService',
    );
    gh.lazySingleton<_i691.IAuthLocalDataSource>(
      () => _i492.AuthLocalDataSourceImpl(gh<_i831.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i307.RefreshTokenInterceptor>(
      () => registerModule.refreshTokenInterceptor(
        gh<_i691.IAuthLocalDataSource>(),
        gh<_i620.AuthApiService>(instanceName: 'refreshAuthApiService'),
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
    gh.lazySingleton<_i627.StoreApiService>(
      () => registerModule.storeApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i389.DiscoveryApiService>(
      () => registerModule.discoveryApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i769.ProfileApiService>(
      () => registerModule.profileApiService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i466.IDiscoveryRemoteDataSource>(
      () =>
          _i584.DiscoveryRemoteDataSourceImpl(gh<_i389.DiscoveryApiService>()),
    );
    gh.lazySingleton<_i747.IDiscoveryRepository>(
      () =>
          _i848.DiscoveryRepositoryImpl(gh<_i466.IDiscoveryRemoteDataSource>()),
    );
    gh.lazySingleton<_i775.IAuthRemoteDataSource>(
      () => _i940.AuthRemoteDataSourceImpl(
        gh<_i620.AuthApiService>(),
        gh<_i691.IAuthLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i762.IStoreRemoteDataSource>(
      () => _i416.StoreRemoteDataSourceImpl(gh<_i627.StoreApiService>()),
    );
    gh.factory<_i941.DiscoveryBloc>(
      () => _i941.DiscoveryBloc(gh<_i747.IDiscoveryRepository>()),
    );
    gh.lazySingleton<_i637.IProfileRemoteDataSource>(
      () => _i621.ProfileRemoteDataSourceImpl(gh<_i769.ProfileApiService>()),
    );
    gh.lazySingleton<_i88.IAuthRepository>(
      () => _i835.AuthRepositoryImpl(gh<_i775.IAuthRemoteDataSource>()),
    );
    gh.lazySingleton<_i967.IProfileRepository>(
      () => _i485.ProfileRepositoryImpl(gh<_i637.IProfileRemoteDataSource>()),
    );
    gh.lazySingleton<_i974.IStoreRepository>(
      () => _i308.StoreRepositoryImpl(gh<_i762.IStoreRemoteDataSource>()),
    );
    gh.factory<_i807.AuthBloc>(
      () => _i807.AuthBloc(gh<_i88.IAuthRepository>()),
    );
    gh.factory<_i37.VerifyEmailCubit>(
      () => _i37.VerifyEmailCubit(gh<_i88.IAuthRepository>()),
    );
    gh.factory<_i300.ProfileCubit>(
      () => _i300.ProfileCubit(gh<_i967.IProfileRepository>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i464.RegisterModule {}
