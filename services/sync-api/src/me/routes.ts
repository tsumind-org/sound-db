import { Hono } from 'hono';
import { deleteCookie } from 'hono/cookie';

import { requireUser } from '../auth/middleware';
import { userJson } from '../auth/routes';
import { SESSION_COOKIE } from '../auth/tokens';
import type { AppEnv } from '../env';
import { audit } from '../lib/audit';
import { ApiError } from '../lib/errors';

/**
 * Tài khoản Sound Db (ADR-0009, PRODUCT_POLICY 7.7): máy chủ chỉ giữ định danh, thiết bị đã dùng và nhật ký an ninh.
 * Dữ liệu đo KHÔNG BAO GIỜ lên máy chủ - không có API nhận/đọc bản ghi đo. Quyền lợi Pro không qua máy chủ nữa (ADR-0008,
 * Phase S8): app kiểm `.tsulic`/cửa hàng trên thiết bị; kênh RP tới tsumind.com và bảng `entitlements` đã gỡ (0005).
 */

export const meRoutes = new Hono<AppEnv>();
meRoutes.use('/api/v1/me', requireUser);
meRoutes.use('/api/v1/me/*', requireUser);

meRoutes.get('/api/v1/me', async (c) => {
  const { userId, deviceId } = c.get('auth');
  const db = c.env.DB;
  const user = await db
    .prepare('SELECT id, email, email_verified, display_name, avatar_url FROM users WHERE id = ?')
    .bind(userId)
    .first<Parameters<typeof userJson>[0]>();
  if (!user) throw new ApiError(401, 'unauthenticated', 'Tài khoản không còn tồn tại.');
  return c.json({ ...userJson(user), current_device_id: deviceId });
});

meRoutes.get('/api/v1/me/devices', async (c) => {
  const { userId } = c.get('auth');
  const rows = await c.env.DB.prepare(
    `SELECT id, name, platform, created_at, last_seen_at FROM devices
     WHERE user_id = ? AND revoked_at IS NULL ORDER BY last_seen_at DESC LIMIT 200`,
  )
    .bind(userId)
    .all();
  return c.json({ devices: rows.results });
});

meRoutes.delete('/api/v1/me/devices/:id', async (c) => {
  const { userId } = c.get('auth');
  const id = c.req.param('id');
  const t = Date.now();
  const res = await c.env.DB.prepare('UPDATE devices SET revoked_at = ? WHERE id = ? AND user_id = ? AND revoked_at IS NULL')
    .bind(t, id, userId)
    .run();
  if (res.meta.changes !== 1) throw new ApiError(404, 'not_found', 'Không tìm thấy thiết bị.');
  await c.env.DB.prepare('DELETE FROM refresh_tokens WHERE device_id = ?').bind(id).run();
  await audit(c, userId, 'device_revoked', id);
  return c.body(null, 204);
});

meRoutes.get('/api/v1/me/activity', async (c) => {
  const { userId } = c.get('auth');
  const rows = await c.env.DB.prepare('SELECT event, detail, at FROM audit_log WHERE user_id = ? ORDER BY at DESC LIMIT 50')
    .bind(userId)
    .all();
  return c.json({ events: rows.results });
});

/**
 * Tải dữ liệu tài khoản máy chủ đang giữ (quyền xem/mang dữ liệu đi - Luật 91/2025/QH15, PRODUCT_POLICY 7.7): hồ sơ,
 * thiết bị, nhật ký an ninh. Dữ liệu đo nằm trên thiết bị, xuất từ app.
 */
meRoutes.get('/api/v1/me/export', async (c) => {
  const { userId } = c.get('auth');
  const db = c.env.DB;
  const [user, devices, events] = await db.batch([
    db.prepare('SELECT id, email, email_verified, display_name, avatar_url, created_at FROM users WHERE id = ?').bind(userId),
    db.prepare('SELECT id, name, platform, created_at, last_seen_at, revoked_at FROM devices WHERE user_id = ?').bind(userId),
    db.prepare('SELECT event, detail, at FROM audit_log WHERE user_id = ? ORDER BY at DESC').bind(userId),
  ]);
  c.header('Content-Disposition', 'attachment; filename="sound-db-tai-khoan.json"');
  return c.json({
    exported_at: new Date().toISOString(),
    user: user?.results[0] ?? null,
    devices: devices?.results ?? [],
    activity: events?.results ?? [],
  });
});

/** Xóa tài khoản Sound Db và mọi dữ liệu máy chủ giữ về nó (danh tính trên cổng tài khoản không bị ảnh hưởng). */
meRoutes.delete('/api/v1/me', async (c) => {
  const { userId } = c.get('auth');
  if (c.req.header('X-Sdb-Confirm') !== 'xoa-vinh-vien') {
    throw new ApiError(400, 'confirm_required', 'Cần xác nhận xóa vĩnh viễn.');
  }
  await c.env.DB.batch([
    c.env.DB.prepare('DELETE FROM refresh_tokens WHERE user_id = ?').bind(userId),
    c.env.DB.prepare('DELETE FROM web_sessions WHERE user_id = ?').bind(userId),
    c.env.DB.prepare('DELETE FROM devices WHERE user_id = ?').bind(userId),
    c.env.DB.prepare('DELETE FROM app_codes WHERE user_id = ?').bind(userId),
    c.env.DB.prepare('DELETE FROM audit_log WHERE user_id = ?').bind(userId),
    c.env.DB.prepare('DELETE FROM users WHERE id = ?').bind(userId),
  ]);
  deleteCookie(c, SESSION_COOKIE, { path: '/', secure: true });
  return c.body(null, 204);
});
