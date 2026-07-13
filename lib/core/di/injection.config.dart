// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/auth/data/repositories/api_auth_repository.dart'
    as _i309;
import '../../features/auth/data/repositories/mock_auth_repository.dart'
    as _i703;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/presentation/cubit/auth_cubit.dart' as _i117;
import '../../features/kitchen/data/repositories/api_kitchen_repository.dart'
    as _i824;
import '../../features/kitchen/data/repositories/mock_kitchen_repository.dart'
    as _i204;
import '../../features/kitchen/domain/repositories/kitchen_repository.dart'
    as _i933;
import '../../features/kitchen/presentation/cubit/kitchen_order_cubit.dart'
    as _i698;
import '../../features/manager/data/repositories/api_manager_repository.dart'
    as _i857;
import '../../features/manager/data/repositories/mock_manager_repository.dart'
    as _i647;
import '../../features/manager/domain/repositories/manager_repository.dart'
    as _i700;
import '../../features/manager/presentation/cubit/manager_cubit.dart' as _i563;
import '../../features/store/data/repositories/api_store_repository.dart'
    as _i1024;
import '../../features/store/data/repositories/mock_store_repository.dart'
    as _i186;
import '../../features/store/domain/repositories/store_repository.dart'
    as _i616;
import '../../features/store/presentation/cubit/store_order_cubit.dart'
    as _i459;
import '../network/api_client.dart' as _i557;
import '../network/mock_database.dart' as _i338;

const String _dev = 'dev';
const String _prod = 'prod';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i557.TokenManager>(() => _i557.TokenManager());
    gh.lazySingleton<_i338.MockDatabase>(() => _i338.MockDatabase());
    gh.lazySingleton<_i557.ApiClient>(
      () => _i557.ApiClient(gh<_i557.TokenManager>()),
    );
    gh.lazySingleton<_i616.StoreRepository>(
      () => _i186.MockStoreRepository(gh<_i338.MockDatabase>()),
      registerFor: {_dev},
    );
    gh.lazySingleton<_i933.KitchenRepository>(
      () => _i204.MockKitchenRepository(gh<_i338.MockDatabase>()),
      registerFor: {_dev},
    );
    gh.lazySingleton<_i700.ManagerRepository>(
      () => _i857.ApiManagerRepository(gh<_i557.ApiClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i700.ManagerRepository>(
      () => _i647.MockManagerRepository(gh<_i338.MockDatabase>()),
      registerFor: {_dev},
    );
    gh.lazySingleton<_i787.AuthRepository>(
      () => _i309.ApiAuthRepository(
        gh<_i557.ApiClient>(),
        gh<_i557.TokenManager>(),
        gh<_i338.MockDatabase>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i563.ManagerCubit>(
      () => _i563.ManagerCubit(gh<_i700.ManagerRepository>()),
    );
    gh.lazySingleton<_i787.AuthRepository>(
      () => _i703.MockAuthRepository(
        gh<_i338.MockDatabase>(),
        gh<_i557.TokenManager>(),
      ),
      registerFor: {_dev},
    );
    gh.lazySingleton<_i933.KitchenRepository>(
      () => _i824.ApiKitchenRepository(gh<_i557.ApiClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i616.StoreRepository>(
      () => _i1024.ApiStoreRepository(gh<_i557.ApiClient>()),
      registerFor: {_prod},
    );
    gh.factory<_i698.KitchenOrderCubit>(
      () => _i698.KitchenOrderCubit(gh<_i933.KitchenRepository>()),
    );
    gh.factory<_i459.StoreOrderCubit>(
      () => _i459.StoreOrderCubit(gh<_i616.StoreRepository>()),
    );
    gh.factory<_i117.AuthCubit>(() => _i117.AuthCubit(
          gh<_i787.AuthRepository>(),
          gh<_i557.TokenManager>(),
        ));
    return this;
  }
}
