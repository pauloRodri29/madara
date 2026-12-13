import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import 'data/datasources/sample_item_fake_datasource.dart';
import 'data/datasources/sample_item_remote_datasource.dart';
import 'data/repositories/sample_item_repository_impl.dart';
import 'domain/repositories/sample_item_repository.dart';
import 'domain/usecases/get_sample_item_list_usecase.dart';
import 'presentation/sample_item_controller.dart';

/// Monta as peças da feature. Registre em `AppDependencies`
/// (`core/di/injection.dart`).
class SampleItemModule {
  SampleItemModule(this._api);

  final ApiClient _api;

  late final SampleItemRepository repository = SampleItemRepositoryImpl(
    ApiConfig.useFake
        ? SampleItemFakeDatasource()
        : SampleItemRemoteDatasource(_api),
  );

  /// Um controller novo por tela (a tela o descarta).
  SampleItemController controller() =>
      SampleItemController(GetSampleItemListUsecase(repository));
}
