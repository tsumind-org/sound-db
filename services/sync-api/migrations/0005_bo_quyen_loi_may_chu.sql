-- Phase S8 (ADR-0008, phiếu HD-0013): quyền lợi TsuMIND Pro kiểm TRÊN THIẾT BỊ (`.tsulic` + cửa hàng). Máy chủ không còn
-- hỏi tsumind.com qua kênh RP, không giữ đệm quyền lợi ⇒ bỏ bảng `entitlements` (0002) cùng dữ liệu đệm (pro_until,
-- huy hiệu, JWS, devices_30d) - tối thiểu hoá dữ liệu, không còn nơi dùng.
DROP TABLE IF EXISTS entitlements;
