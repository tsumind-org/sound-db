import { env } from 'cloudflare:test';
import { describe, expect, it } from 'vitest';

import type { Env } from '../src/env';
import { cleanup } from '../src/maintenance';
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

  it('dọn dữ liệu cũ hết hạn, giữ mục còn hạn', async () => {
    const now = Date.now();
    const them = (at: number) => env.DB.prepare('INSERT INTO audit_log (event, at) VALUES (?, ?)').bind('login', at).run();
    await them(now - 366 * 24 * 3600 * 1000);
    await them(now);
    await cleanup(env as unknown as Env, now);
    const con = await env.DB.prepare('SELECT at FROM audit_log').all<{ at: number }>();
    expect(con.results.map((r) => r.at)).toEqual([now]);
  });
});
