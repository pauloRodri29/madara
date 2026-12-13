// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/errors/errors.dart';
import '../../../lib/features/sample_item/data/datasources/sample_item_datasource.dart';
import '../../../lib/features/sample_item/data/datasources/sample_item_fake_datasource.dart';
import '../../../lib/features/sample_item/data/models/sample_item_model.dart';
import '../../../lib/features/sample_item/data/repositories/sample_item_repository_impl.dart';
import '../../../lib/features/sample_item/domain/usecases/get_sample_item_list_usecase.dart';

class _OfflineDatasource implements SampleItemDatasource {
  @override
  Future<List<SampleItemModel>> getAll() => throw const NetworkException();
}

void main() {
  test('devolve os dados do datasource', () async {
    final usecase = GetSampleItemListUsecase(SampleItemRepositoryImpl(
        SampleItemFakeDatasource(delay: Duration.zero)));
    final items = (await usecase()).getOrElse(() => throw 'Left');
    expect(items, isNotEmpty);
  });

  test('erro do datasource vira Failure', () async {
    final result = await GetSampleItemListUsecase(
        SampleItemRepositoryImpl(_OfflineDatasource()))();
    result.fold((f) => expect(f, isA<NetworkFailure>()), (_) => fail('Right'));
  });

  test('SampleItemModel lê e grava JSON', () {
    final item = SampleItemModel.fromJson({'id': 1, 'title': 'A'});
    expect(SampleItemModel.fromJson(item.toJson()), item);
  });
}
