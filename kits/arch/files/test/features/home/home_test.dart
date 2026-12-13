// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/errors/errors.dart';
import '../../../lib/features/home/data/datasources/home_datasource.dart';
import '../../../lib/features/home/data/datasources/home_fake_datasource.dart';
import '../../../lib/features/home/data/models/home_item_model.dart';
import '../../../lib/features/home/data/repositories/home_repository_impl.dart';
import '../../../lib/features/home/domain/usecases/get_home_items_usecase.dart';

class _OfflineDatasource implements HomeDatasource {
  @override
  Future<List<HomeItemModel>> getItems() => throw const NetworkException();
}

void main() {
  test('devolve os itens do datasource', () async {
    final usecase = GetHomeItemsUsecase(
        HomeRepositoryImpl(HomeFakeDatasource(delay: Duration.zero)));
    final items = (await usecase()).getOrElse(() => throw 'Left');
    expect(items, hasLength(3));
  });

  test('erro do datasource vira Failure', () async {
    final result =
        await GetHomeItemsUsecase(HomeRepositoryImpl(_OfflineDatasource()))();
    result.fold((f) => expect(f, isA<NetworkFailure>()), (_) => fail('Right'));
  });

  test('HomeItemModel lê e grava JSON', () {
    final item = HomeItemModel.fromJson({'id': 1, 'title': 'A'});
    expect(item.subtitle, isNull);
    expect(HomeItemModel.fromJson(item.toJson()), item);
  });
}
