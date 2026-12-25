import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../failures/business_failure.dart';

abstract interface class ShopRepository {
  /// The owner's own shop name, printed on top of messages. Empty until
  /// they set it.
  String get shopName;

  Future<Result<Unit, BusinessFailure>> saveShopName(String name);
}
