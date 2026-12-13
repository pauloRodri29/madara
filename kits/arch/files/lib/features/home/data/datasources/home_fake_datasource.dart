import '../models/home_item_model.dart';
import 'home_datasource.dart';

/// Itens em memória, para rodar sem backend (sem `API_URL`).
class HomeFakeDatasource implements HomeDatasource {
  HomeFakeDatasource({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  @override
  Future<List<HomeItemModel>> getItems() async {
    await Future<void>.delayed(delay);
    return const [
      HomeItemModel(id: '1', title: 'Primeiro item', subtitle: 'Dados falsos'),
      HomeItemModel(id: '2', title: 'Segundo item', subtitle: 'Sem API_URL'),
      HomeItemModel(id: '3', title: 'Terceiro item'),
    ];
  }
}
