import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../failures/business_failure.dart';
import '../repositories/shop_repository.dart';

final class GetShopNameUseCase {
  GetShopNameUseCase(this.repository);

  final ShopRepository repository;

  String call() => repository.shopName;
}

final class SetShopNameUseCase {
  SetShopNameUseCase(this.repository);

  final ShopRepository repository;

  Future<Result<Unit, BusinessFailure>> call(String name) {
    return repository.saveShopName(name.trim());
  }
}
