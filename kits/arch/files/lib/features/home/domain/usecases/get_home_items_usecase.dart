import '../../../../core/errors/errors.dart';
import '../entities/home_item_entity.dart';
import '../repositories/home_repository.dart';

class GetHomeItemsUsecase {
  const GetHomeItemsUsecase(this._repository);

  final HomeRepository _repository;

  Future<Either<Failure, List<HomeItemEntity>>> call() =>
      _repository.getItems();
}
