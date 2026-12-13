import '../../../../core/errors/errors.dart';
import '../../domain/entities/home_item_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._datasource);

  final HomeDatasource _datasource;

  @override
  Future<Either<Failure, List<HomeItemEntity>>> getItems() =>
      guard(_datasource.getItems);
}
