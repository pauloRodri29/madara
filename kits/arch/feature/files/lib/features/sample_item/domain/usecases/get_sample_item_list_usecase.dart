import '../../../../core/errors/errors.dart';
import '../entities/sample_item_entity.dart';
import '../repositories/sample_item_repository.dart';

class GetSampleItemListUsecase {
  const GetSampleItemListUsecase(this._repository);

  final SampleItemRepository _repository;

  Future<Either<Failure, List<SampleItemEntity>>> call() =>
      _repository.getAll();
}
