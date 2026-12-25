-- ADR-0013: Sound Db không còn tài khoản, không route nào đọc hay ghi các bảng này. Chủ dự án đồng ý xoá hẳn ngày 25/12/2026.
-- Không đảo ngược được. Bảng con xoá trước vì có khoá ngoại tới users, devices.
DROP TABLE IF EXISTS app_codes;
DROP TABLE IF EXISTS login_requests;
DROP TABLE IF EXISTS refresh_tokens;
DROP TABLE IF EXISTS web_sessions;
DROP TABLE IF EXISTS devices;
DROP TABLE IF EXISTS audit_log;
DROP TABLE IF EXISTS rate_limits;
DROP TABLE IF EXISTS users;
