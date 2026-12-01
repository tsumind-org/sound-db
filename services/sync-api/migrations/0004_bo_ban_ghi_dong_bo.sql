-- ADR-0009 (SYN1, PRODUCT_POLICY 7 v2.0.0): dữ liệu đo chỉ ở thiết bị, máy chủ không giữ bản ghi đo nào nữa.
-- Xoá bảng bản ghi đồng bộ (phiên đo, hồ sơ hiệu chuẩn) cùng chỉ mục + con trỏ `rev` của người dùng.
-- Dữ liệu trên D1 production lúc này chỉ là dữ liệu thử của chủ dự án (đo 20/11/2026: 1 tài khoản).
DROP INDEX IF EXISTS records_user_rev;
DROP INDEX IF EXISTS records_user_kind_started;
DROP TABLE IF EXISTS records;
ALTER TABLE users DROP COLUMN rev;
