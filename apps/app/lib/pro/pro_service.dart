import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import '../data/database.dart';
import 'license_keys.dart';
import 'store_pro.dart';

/// Mã sản phẩm của Sound Db: `product` trong `.tsulic` (PRODUCT_POLICY 7.4) và `?app=` của trang Pro/Ủng hộ.
const sounddbProductId = 'sounddb';

/// Bản phát hành qua Google Play (`--dart-define=SOUNDDB_STORE=play`): `MUST NOT` dẫn ra thanh toán web
/// (PRODUCT_POLICY 4.3, 7.3). Quyền lợi Pro của bản Play lấy từ Play Billing.
const storeChannel = String.fromEnvironment('SOUNDDB_STORE', defaultValue: 'direct');
bool get isPlayBuild => storeChannel == 'play';

/// Trang Pro / Ủng hộ (VietQR) - chỉ mở bằng trình duyệt, không kèm định danh nào ngoài mã sản phẩm (PRODUCT_POLICY 7.4).
Uri get proBuyUrl => Uri.https(TsuMindEndpoints.domain, '/pro', {'app': sounddbProductId});
Uri get donateUrl => Uri.https(TsuMindEndpoints.domain, '/ung-ho', {'app': sounddbProductId});

/// Khoá cục bộ của cơ chế quyền lợi cũ qua tài khoản (JWS, JWKS, mã cài đặt, khoá DPoP) - ADR-0008 đã bỏ; xoá ở lần
/// chạy đầu của bản mới (phiếu HD-0013). `tsu.dpop.key` Sound Db chưa từng dùng, xoá cho chắc.
const legacyEntitlementKeys = ['tsu.entitlements.jws', 'tsu.entitlements.jwks', 'tsu.installation_id', 'tsu.dpop.key'];

/// Lựa chọn hiện/ẩn huy hiệu (PRODUCT_POLICY 4.1) - lưu cục bộ.
const badgeDisplayKey = 'sounddb.badge_display';

/// Nối kho `kv` của SQLite cục bộ vào giao diện lưu trữ của `tsumind_ui`.
class LocalKeyValueStore implements TsuKeyValueStore {
  LocalKeyValueStore(this._store);
  final LocalStore _store;

  @override
  Future<String?> read(String key) => _store.getValue(key);
  @override
  Future<void> write(String key, String value) => _store.setValue(key, value);
  @override
  Future<void> delete(String key) => _store.removeValue(key);
}

/// Nguồn cửa hàng mặc định: Play Billing chỉ ở bản Play trên Android, còn lại không có.
StoreProSource defaultStoreProSource() =>
    isPlayBuild && !kIsWeb && Platform.isAndroid ? PlayStoreProSource() : const NoStoreProSource();

/// Quyền lợi TsuMIND Pro trên THIẾT BỊ (ADR-0008, PRODUCT_POLICY 3.6, 7.4): `.tsulic` đã nhập (kiểm chữ ký Ed25519
/// ngoại tuyến mỗi lần đọc) gộp với trạng thái cửa hàng. Không tài khoản, không máy chủ quyền lợi, không gọi mạng
/// (trừ thư viện cửa hàng ở bản Play - E3). Chỉ là tiện nghi giao diện: Q1 huy hiệu, Q2 chủ đề màu (ADR-0009).
class ProService extends ChangeNotifier {
  ProService(
    LocalStore store, {
    TsuLicenseStore? licenses,
    StoreProSource? storeSource,
    Set<String>? revokedIds,
    bool Function()? offline,
  }) : this.withKv(
         LocalKeyValueStore(store),
         licenses: licenses,
         storeSource: storeSource,
         revokedIds: revokedIds,
         offline: offline,
       );

  ProService.withKv(
    this.kv, {
    TsuLicenseStore? licenses,
    StoreProSource? storeSource,
    Set<String>? revokedIds,
    bool Function()? offline,
  }) : licenses =
           licenses ??
           TsuLicenseStore(
             verifier: TsuLicenseVerifier(product: sounddbProductId, publicKeys: tsuLicensePublicKeys),
             store: kv,
           ),
       _store = storeSource ?? defaultStoreProSource(),
       revokedIds = revokedIds ?? const {},
       _offline = offline ?? _never;

  static bool _never() => false;

  final TsuKeyValueStore kv;
  final TsuLicenseStore licenses;
  final StoreProSource _store;

  /// Chế độ ngoại tuyến hoàn toàn ⇒ không hỏi cửa hàng (`.tsulic` vẫn kiểm được, không cần mạng).
  final bool Function() _offline;

  /// `revoked_lic` của bản kê phiên bản đã kiểm chữ ký. Sound Db chưa đọc bản kê nào trong app (cập nhật qua cửa hàng /
  /// winget / scoop) ⇒ rỗng; thu hồi có hiệu lực khi app có bước đọc bản kê (AGENTS.md B.4).
  final Set<String> revokedIds;

  TsuProStatus status = TsuProStatus.free;
  TsuBadgeKind badgeDisplay = TsuBadgeKind.both;

  /// Nhắc gia hạn 7 ngày cuối / báo hết kỳ (7.6) - MỘT controller cho cả tiến trình (nối vòng đời app).
  late final ProRenewalController renewal = ProRenewalController(store: kv);

  Future<TsuProStatus>? _refreshing;

  /// Lượt làm mới đang chạy (hoặc trạng thái hiện tại) - để màn chính chờ trước khi quyết định nhắc.
  Future<TsuProStatus> get settled => _refreshing ?? Future.value(status);

  bool get isPro => status.isPro(DateTime.now());
  DateTime? get proUntil => status.proUntil;

  /// Huy hiệu được hiện (đã lọc theo lựa chọn hiện/ẩn).
  TsuBadgeKind get badge => status.badge(DateTime.now(), display: badgeDisplay);

  /// Lúc mở app: xoá khoá cục bộ của các tính năng đã bỏ (gọi lại vô hại), đọc lựa chọn huy hiệu, đọc `.tsulic` đã lưu.
  /// Không gọi mạng (cửa hàng hỏi ở [refresh]).
  Future<void> load() async {
    await removeLegacyLocalKeys(kv);
    for (final k in legacyEntitlementKeys) {
      await kv.delete(k);
    }
    final raw = await kv.read(badgeDisplayKey);
    badgeDisplay = raw == null ? TsuBadgeKind.both : TsuBadgeKind.parse(raw);
    status = await licenses.status(revokedIds: revokedIds);
    notifyListeners();
  }

  /// Đọc lại `.tsulic` + hỏi cửa hàng (bản Play). Gọi khi mở app / quay lại app. Không bao giờ ném lỗi.
  Future<TsuProStatus> refresh() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<TsuProStatus> _refresh() async {
    var s = TsuProStatus.free;
    try {
      s = await licenses.status(revokedIds: revokedIds);
    } catch (e) {
      debugPrint('tsulic: $e');
    }
    // Cửa hàng không trả ngày hết hạn ⇒ activeNow: có Pro, không nhắc gia hạn. Không lưu - hỏi lại mỗi lần mở.
    if (!_offline() && await _store.hasActivePro()) s = s.merge(const TsuProStatus.activeNow());
    status = s;
    notifyListeners();
    return s;
  }

  /// Nhập `.tsulic` (tệp, chuỗi dán hoặc QR). Không hợp lệ ⇒ [TsuLicenseException], không lưu gì.
  Future<TsuLicense> addLicense(String text) async {
    final license = await licenses.add(text, revokedIds: revokedIds);
    await refresh();
    return license;
  }

  Future<void> setBadgeDisplay(TsuBadgeKind display) async {
    badgeDisplay = display;
    await kv.write(badgeDisplayKey, display.name);
    notifyListeners();
  }
}
