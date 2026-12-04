import { env } from 'cloudflare:test';
import { describe, expect, it } from 'vitest';

import { cleanup } from '../src/maintenance';
import { appLogin, call, fakeIdp } from './helpers';

async function login(sub: string) {
  const idp = await fakeIdp({ sub });
  const { body } = await appLogin(idp);
  return { Authorization: `Bearer ${body.access_token}`, 'content-type': 'application/json' };
}

describe('tài khoản - dữ liệu đo không lên máy chủ (ADR-0009, PRODUCT_POLICY 7.1 N2, 7.7)', () => {
  it('mọi API bản ghi đo cũ đã bỏ (404), kể cả khi đã đăng nhập', async () => {
    const a = await login('no-records');
    const payload = JSON.stringify({ changes: [{ kind: 'session', id: 'x', updated_at: 1, deleted: false, data: {} }] });
    for (const [method, path, body] of [
      ['POST', '/api/v1/sync/push', payload],
      ['GET', '/api/v1/sync/pull?since=0', undefined],
      ['GET', '/api/v1/sessions', undefined],
      ['GET', '/api/v1/sessions/x', undefined],
      ['PATCH', '/api/v1/sessions/x', '{"label":"a"}'],
      ['DELETE', '/api/v1/sessions/x', undefined],
    ] as const) {
      expect((await call(path, { method, headers: a, body })).status, `${method} ${path}`).toBe(404);
    }
    const tables = await env.DB.prepare("SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'records'").all();
    expect(tables.results).toHaveLength(0);
  });

  it('/api/v1/me không còn thống kê bản ghi; xuất chỉ dữ liệu tài khoản', async () => {
    const a = await login('acct-export');
    const me = (await (await call('/api/v1/me', { headers: a })).json()) as Record<string, unknown>;
    expect(me).not.toHaveProperty('stats');
    const res = await call('/api/v1/me/export', { headers: a });
    expect(res.status).toBe(200);
    const body = (await res.json()) as Record<string, unknown>;
    expect(Object.keys(body).sort()).toEqual(['activity', 'devices', 'exported_at', 'user']);
    expect(body).not.toHaveProperty('records');
    expect((body.devices as unknown[]).length).toBe(1);
  });

  it('xoá tài khoản cần xác nhận, xoá sạch dữ liệu máy chủ giữ', async () => {
    const a = await login('acct-delete');
    expect((await call('/api/v1/me', { method: 'DELETE', headers: a })).status).toBe(400);
    const res = await call('/api/v1/me', { method: 'DELETE', headers: { ...a, 'X-Sdb-Confirm': 'xoa-vinh-vien' } });
    expect(res.status).toBe(204);
    const left = await env.DB.prepare("SELECT COUNT(*) AS n FROM users WHERE oidc_sub = 'acct-delete'").first<{ n: number }>();
    expect(left?.n).toBe(0);
    expect((await call('/api/v1/me', { headers: a })).status).toBe(401);
  });

  it('thu hồi thiết bị chặn ngay access token của nó', async () => {
    const a = await login('revoker');
    const me = (await (await call('/api/v1/me', { headers: a })).json()) as any;
    const res = await call(`/api/v1/me/devices/${me.current_device_id}`, { method: 'DELETE', headers: a });
    expect(res.status).toBe(204);
    expect((await call('/api/v1/me', { headers: a })).status).toBe(401);
  });

  it('S8 (ADR-0008): không còn quyền lợi trên máy chủ - /me/entitlements 404, /me không có `pro`, bảng đã bỏ', async () => {
    const a = await login('no-entitlements');
    expect((await call('/api/v1/me/entitlements', { headers: a })).status).toBe(404);
    const me = (await (await call('/api/v1/me', { headers: a })).json()) as Record<string, unknown>;
    expect(me).not.toHaveProperty('pro');
    const t = await env.DB.prepare("SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'entitlements'").all();
    expect(t.results).toHaveLength(0);
    expect(env).not.toHaveProperty('RP_PRIVATE_JWK');
  });

  it('dọn dữ liệu hết hạn không lỗi', async () => {
    await cleanup(env, Date.now() + 400 * 24 * 3600 * 1000);
  });
});
