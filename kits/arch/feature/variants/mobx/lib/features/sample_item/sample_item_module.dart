import 'package:get_it/get_it.dart';

import '../../core/network/api_config.dart';
import 'data/datasources/sample_item_datasource.dart';
import 'data/datasources/sample_item_fake_datasource.dart';
import 'data/datasources/sample_item_remote_datasource.dart';
import 'data/repositories/sample_item_repository_impl.dart';
import 'domain/repositories/sample_item_repository.dart';
import 'domain/usecases/get_sample_item_list_usecase.dart';
import 'presentation/sample_item_store.dart';

/// Registra as peças da feature no get_it. Chame em `setupInjection`
/// (`core/di/injection.dart`).
abstract final class SampleItemModule {
  static void register(GetIt getIt) {
    getIt
      ..registerLazySingleton<SampleItemDatasource>(() => ApiConfig.useFake
          ? SampleItemFakeDatasource()
          : SampleItemRemoteDatasource(getIt()))
      ..registerLazySingleton<SampleItemRepository>(
          () => SampleItemRepositoryImpl(getIt()))
      ..registerFactory(() => GetSampleItemListUsecase(getIt()))
      // Um store novo por tela.
      ..registerFactory(() => SampleItemStore(getIt()));
  }
}
