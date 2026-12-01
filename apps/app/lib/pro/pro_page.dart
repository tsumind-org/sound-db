import 'package:flutter/material.dart';
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_scope.dart';
import '../core/format.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import '../widgets/common.dart';
import 'pro_service.dart';

/// Giá TsuMIND Pro trên web (VNĐ đã gồm thuế, PRODUCT_POLICY 7.2). Bản cửa hàng hiện giá cửa hàng trả về.
const proPriceVnd = '490.000 ₫';

/// Quyền lợi Pro ĐANG CHẠY THẬT trong Sound Db (PRODUCT_POLICY 3.7.3 điểm 2, ADR-0009): Q1 huy hiệu + Q2 chủ đề màu
/// (bộ chọn ở Cài đặt › Giao diện). Không mở khoá chức năng đo nào.
const soundDbProBenefits = {ProBenefit.badge, ProBenefit.proTheme};

String _date(DateTime d) => formatDate(d.toLocal());

/// Màn Pro / Ủng hộ - lối vào thụ động từ Cài đặt › Tài khoản (PRODUCT_POLICY 3.7.2), không bao giờ tự hiện.
///
/// Trạng thái gói của tài khoản ở trên; phần mua là `ProPurchaseSheet` dùng chung (câu định vị → quyền lợi đang chạy
/// thật → điều khoản 7.5 + liên kết → ô xác nhận không chọn sẵn → nút mua vô hiệu tới khi đánh dấu). Ngoài cửa hàng ⇒
/// thanh toán trên tsudev.com (không nhúng thanh toán vào app). Bản Play ⇒ không dẫn ra web (Play Billing nối sau, B2).
class ProPage extends StatelessWidget {
  const ProPage({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final pro = services.pro;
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
          // 40 % chiều cao, tự cuộn khi chữ cỡ lớn), màn mua chiếm phần còn lại.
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
                    TsuBadge(kind: pro.state.badge),
                  ],
                ),
                const SizedBox(height: SdbSpacing.s2),
                Text(
                  key: const Key('pro-status-line'),
                  active
                      ? l.proActiveLine(_date(until!))
                      : until != null && until.millisecondsSinceEpoch > 0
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
                    if (services.auth.signedIn)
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
                        icon: const TsuDevMark(),
                        label: Text(l.supportTsudev),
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
                  constraints: BoxConstraints(maxHeight: box.maxHeight * 0.4),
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
