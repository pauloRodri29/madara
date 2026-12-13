import '../../../../core/errors/errors.dart';
import '../entities/sample_item_entity.dart';

abstract interface class SampleItemRepository {
  Future<Either<Failure, List<SampleItemEntity>>> getAll();
}
