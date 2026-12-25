import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../../domain/failures/business_failure.dart';
import '../../domain/repositories/shop_repository.dart';
import '../base/repository.dart';
import '../services/cache/cache_service.dart';

final class ShopRepositoryImpl extends Repository implements ShopRepository {
  ShopRepositoryImpl({required this.local, required super.crashReporter});

  final CacheService local;

  @override
  String get shopName => local.get<String>(CacheKey.shopName) ?? '';

  @override
  Future<Result<Unit, BusinessFailure>> saveShopName(String name) {
    return asyncGuard(() async {
      await local.save(CacheKey.shopName, name);

      return Unit.value;
    });
  }
}
