import 'package:flutter/foundation.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';

/// Mã sản phẩm Pro trên Google Play (PRODUCT_POLICY 7.4): thuê bao `tsudev_pro`, gói cơ sở trả trước `nam`.
const playProProductId = 'tsudev_pro';

/// Nguồn quyền lợi Pro từ cửa hàng. Thư viện cửa hàng phía app không trả ngày hết hạn ⇒ chỉ "có / không".
abstract interface class StoreProSource {
  /// `true` khi cửa hàng báo gói Pro đang hiệu lực. Lỗi / không có cửa hàng ⇒ `false` (không bao giờ ném).
  Future<bool> hasActivePro();
}

/// Bản không phát hành qua cửa hàng (APK trực tiếp, máy tính): không có nguồn cửa hàng.
class NoStoreProSource implements StoreProSource {
  const NoStoreProSource();
  @override
  Future<bool> hasActivePro() async => false;
}

/// Google Play Billing: `queryPurchasesAsync(SUBS)` trả các thuê bao còn hiệu lực trên tài khoản Google của máy (E3 -
/// kênh cửa hàng, ADR-0008). Không gửi gì cho máy chủ TsuMIND. Chỉ tạo ở bản Play trên Android.
class PlayStoreProSource implements StoreProSource {
  BillingClientManager? _manager;

  @override
  Future<bool> hasActivePro() async {
    try {
      final manager = _manager ??= BillingClientManager();
      final r = await manager
          .runWithClient((client) => client.queryPurchases(ProductType.subs))
          .timeout(const Duration(seconds: 15));
      if (r.responseCode != BillingResponse.ok) return false;
      return r.purchasesList.any(
        (p) => p.products.contains(playProProductId) && p.purchaseState == PurchaseStateWrapper.purchased,
      );
    } catch (e) {
      debugPrint('Play Billing: $e');
      return false;
    }
  }
}
