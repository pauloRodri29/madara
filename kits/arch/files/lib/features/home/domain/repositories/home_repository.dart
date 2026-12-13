import '../../../../core/errors/errors.dart';
import '../entities/home_item_entity.dart';

abstract interface class HomeRepository {
  Future<Either<Failure, List<HomeItemEntity>>> getItems();
}
