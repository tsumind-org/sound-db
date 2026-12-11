import 'package:flutter/material.dart';
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_scope.dart';
import '../core/format.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import '../widgets/common.dart';
import 'license_import.dart';
import 'pro_service.dart';

/// Giá TsuMIND Pro trên web (VNĐ đã gồm thuế, PRODUCT_POLICY 7.2). Bản cửa hàng hiện giá cửa hàng trả về.
const proPriceVnd = '490.000 ₫';

/// Quyền lợi Pro ĐANG CHẠY THẬT trong Sound Db (PRODUCT_POLICY 3.7.3 điểm 2, ADR-0009): Q1 huy hiệu + Q2 chủ đề màu
/// (bộ chọn ở Cài đặt › Giao diện). Không mở khoá chức năng đo nào.
const soundDbProBenefits = {ProBenefit.badge, ProBenefit.proTheme};

String _date(DateTime d) => formatDate(d.toLocal());

/// Màn Pro / Ủng hộ - lối vào thụ động từ Cài đặt › TsuMIND Pro (PRODUCT_POLICY 3.7.2), không bao giờ tự hiện.
///
/// Trạng thái quyền lợi TRÊN THIẾT BỊ (ADR-0008) + ba lối nhập `.tsulic` (tệp, dán, QR - 7.4) ở trên; phần mua là
/// `ProPurchaseSheet` dùng chung. Ngoài cửa hàng ⇒ thanh toán VietQR trên trang web (không nhúng thanh toán, không kèm
/// định danh), chủ dự án gửi `.tsulic`. Bản Play ⇒ không dẫn ra web; Pro đọc từ Play Billing.
class ProPage extends StatelessWidget {
  const ProPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pro = AppScope.of(context).pro;
    final p = context.palette;
    final l = context.l10n;
    void open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return Scaffold(
      appBar: AppBar(title: const Text('TsuMIND Pro')),
      body: ListenableBuilder(
        listenable: pro,
        builder: (context, _) {
          final until = pro.proUntil;
          final active = pro.isPro;
          // Màn mua dùng chung tự cuộn (SingleChildScrollView) ⇒ KHÔNG lồng trong ListView: phần trạng thái ở trên (tối đa
          // 45 % chiều cao, tự cuộn khi chữ cỡ lớn), màn mua chiếm phần còn lại.
          final status = Padding(
            padding: const EdgeInsets.fromLTRB(SdbSpacing.s6, SdbSpacing.s4, SdbSpacing.s6, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(l.proStatus, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    TsuBadge(kind: pro.status.badge(DateTime.now())),
                  ],
                ),
                const SizedBox(height: SdbSpacing.s2),
                Text(
                  key: const Key('pro-status-line'),
                  active
                      ? (until == null ? l.proActiveStoreLine : l.proActiveLine(_date(until)))
                      : until != null
                      ? l.proExpiredLine(_date(until))
                      : l.proFreeLine,
                  style: TextStyle(color: p.textSecondary),
                ),
                if (!isPlayBuild) ...[
                  const SizedBox(height: SdbSpacing.s2),
                  Text(l.proPayNote, style: TextStyle(color: p.textMuted, fontSize: 12)),
                ],
                Wrap(
                  spacing: SdbSpacing.s2,
                  children: [
                    TextButton.icon(
                      key: const Key('license-file'),
                      onPressed: () => LicenseImport.fromFile(context),
                      icon: const Icon(Icons.file_open_outlined),
                      label: Text(l.licenseFromFile),
                    ),
                    TextButton.icon(
                      key: const Key('license-paste'),
                      onPressed: () => LicenseImport.fromPaste(context),
                      icon: const Icon(Icons.content_paste),
                      label: Text(l.licensePaste),
                    ),
                    if (LicenseImport.scanSupported)
                      TextButton.icon(
                        key: const Key('license-scan'),
                        onPressed: () => LicenseImport.fromQr(context),
                        icon: const Icon(Icons.qr_code_scanner),
                        label: Text(l.licenseScan),
                      ),
                    if (isPlayBuild)
                      TextButton.icon(
                        onPressed: () => pro.refresh(),
                        icon: const Icon(Icons.refresh),
                        label: Text(l.proCheckAgain),
                      ),
                    // Ủng hộ 20.000-200.000 ₫ (3.7.4): đóng góp tự nguyện, chỉ có huy hiệu Ủng hộ, không mở khoá gì.
                    if (!isPlayBuild)
                      TextButton.icon(
                        key: const Key('pro-donate'),
                        onPressed: () => launchUrl(donateUrl, mode: LaunchMode.externalApplication),
                        icon: const TsuMindMark(),
                        label: Text(l.supportTsuMind),
                      ),
                  ],
                ),
              ],
            ),
          );
          return LayoutBuilder(
            builder: (context, box) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * 0.45),
                  child: SingleChildScrollView(child: status),
                ),
                Expanded(
                  child: isPlayBuild
                      ? Padding(
                          padding: const EdgeInsets.all(SdbSpacing.s6),
                          child: Text(l.proPlaySoon, style: TextStyle(color: p.textMuted)),
                        )
                      : ProPurchaseSheet(
                          key: const Key('pro-purchase'),
                          benefits: soundDbProBenefits,
                          price: proPriceVnd,
                          onOpenPaymentPolicy: () => open(TsuMindEndpoints.paymentPolicy),
                          onOpenTerms: () => open(TsuMindEndpoints.terms),
                          onPurchase: () => launchUrl(proBuyUrl, mode: LaunchMode.externalApplication),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
