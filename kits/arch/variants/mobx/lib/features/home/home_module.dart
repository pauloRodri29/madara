import 'package:get_it/get_it.dart';

import '../../core/network/api_config.dart';
import 'data/datasources/home_datasource.dart';
import 'data/datasources/home_fake_datasource.dart';
import 'data/datasources/home_remote_datasource.dart';
import 'data/repositories/home_repository_impl.dart';
import 'domain/repositories/home_repository.dart';
import 'domain/usecases/get_home_items_usecase.dart';
import 'presentation/home_store.dart';

/// Registra as peças da feature home no get_it.
abstract final class HomeModule {
  static void register(GetIt getIt) {
    getIt
      ..registerLazySingleton<HomeDatasource>(() => ApiConfig.useFake
          ? HomeFakeDatasource()
          : HomeRemoteDatasource(getIt()))
      ..registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(getIt()))
      ..registerFactory(() => GetHomeItemsUsecase(getIt()))
      // Um store novo por tela.
      ..registerFactory(() => HomeStore(getIt(), getIt()));
  }
}
