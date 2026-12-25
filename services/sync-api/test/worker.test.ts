import { env } from 'cloudflare:test';
import { describe, expect, it } from 'vitest';

import { call } from './helpers';

describe('không còn tài khoản (ADR-0013)', () => {
  it.each([
    ['GET', '/auth/web/start'],
    ['GET', '/auth/app/start'],
    ['GET', '/auth/callback?code=x&state=y'],
    ['POST', '/api/v1/auth/token'],
    ['GET', '/api/v1/me'],
    ['DELETE', '/api/v1/me'],
    ['GET', '/api/v1/me/export'],
    ['GET', '/api/v1/devices'],
  ])('%s %s trả 404, không đặt cookie', async (method, path) => {
    const res = await call(path, { method });
    expect(res.status).toBe(404);
    expect(res.headers.getSetCookie()).toEqual([]);
    expect(res.headers.get('Location')).toBeNull();
  });
});

describe('phần còn phục vụ', () => {
  it.each(['https://sound.tsumind.com', 'https://sounddb.tsudev.com'])('health chạy ở %s, đủ header bảo mật', async (origin) => {
    const res = await call('/api/v1/health', {}, origin);
    expect(res.status).toBe(200);
    expect(await res.json()).toMatchObject({ ok: true });
    expect(res.headers.get('Strict-Transport-Security')).toContain('max-age=');
    expect(res.headers.get('Content-Security-Policy')).toContain("default-src 'none'");
    expect(res.headers.get('Cache-Control')).toBe('no-store');
  });
});

describe('cơ sở dữ liệu', () => {
  it('không còn bảng nào chứa dữ liệu tài khoản (migration 0006)', async () => {
    const con = await env.DB.prepare("SELECT name FROM sqlite_master WHERE type = 'table'").all<{ name: string }>();
    const ngoaiCong = con.results.map((r) => r.name).filter((n) => !/^(sqlite_|_cf_|d1_migrations$)/.test(n));
    expect(ngoaiCong).toEqual([]);
  });
});
