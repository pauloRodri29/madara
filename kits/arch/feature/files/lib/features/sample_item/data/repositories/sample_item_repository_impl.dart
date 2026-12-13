import '../../../../core/errors/errors.dart';
import '../../domain/entities/sample_item_entity.dart';
import '../../domain/repositories/sample_item_repository.dart';
import '../datasources/sample_item_datasource.dart';

class SampleItemRepositoryImpl implements SampleItemRepository {
  SampleItemRepositoryImpl(this._datasource);

  final SampleItemDatasource _datasource;

  @override
  Future<Either<Failure, List<SampleItemEntity>>> getAll() =>
      guard(_datasource.getAll);
}
