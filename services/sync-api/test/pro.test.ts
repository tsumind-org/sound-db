import { env } from 'cloudflare:test';
import { describe, expect, it } from 'vitest';

import { appLogin, call, fakeIdp } from './helpers';

const nowS = () => Math.floor(Date.now() / 1000);

async function setup(sub: string, proUntil?: number) {
  const idp = await fakeIdp({ sub, proUntil });
  const { body } = await appLogin(idp);
  const headers = { Authorization: `Bearer ${body.access_token}`, 'content-type': 'application/json' };
  const user = await env.DB.prepare('SELECT id FROM users WHERE oidc_sub = ?').bind(sub).first<{ id: string }>();
  return { idp, headers, userId: user!.id };
}

/** Quyền lợi mới nhất (luôn hỏi lại tsudev.com) - app gọi khi mở app/đăng nhập. */
const ent = (headers: Record<string, string>) => call('/api/v1/me/entitlements', { headers });
const active = async (headers: Record<string, string>) => ((await (await ent(headers)).json()) as { active: boolean }).active;

describe('quyền lợi TsuMIND Pro ở máy chủ (PRODUCT_POLICY 3.7.1 Q1, 7.1 N4, 7.4)', () => {
  it('chưa có Pro ⇒ miễn phí; có Pro ⇒ active + huy hiệu', async () => {
    expect(await active((await setup('free-user', 0)).headers)).toBe(false);
    const pro = await setup('pro-user');
    const body = (await (await ent(pro.headers)).json()) as any;
    expect(body).toMatchObject({ active: true, badge: 'pro' });
    expect(body).not.toHaveProperty('cloud_delete_after');
  });

  it('/api/v1/me dùng đệm quyền lợi trong 24 giờ (không hỏi lại tsudev.com mỗi lượt)', async () => {
    const { idp, headers } = await setup('cache-user');
    expect((await call('/api/v1/me', { headers })).status).toBe(200);
    const calls = idp.rpCalls;
    expect((await call('/api/v1/me', { headers })).status).toBe(200);
    expect(idp.rpCalls).toBe(calls);
  });
  it('trang Tài khoản (/api/v1/me) hiện Pro thật và lưu đệm quyền lợi (sự cố 21/11 entitlements_unavailable)', async () => {
    const until = nowS() + 200 * 24 * 3600;
    const { headers, userId } = await setup('acct-user', until);
    const res = await call('/api/v1/me', { headers });
    expect(res.status).toBe(200);
    const me = (await res.json()) as { pro: { active: boolean; pro_until: number } | null; stats?: unknown };
    expect(me.stats).toBeUndefined();
    expect(me.pro).toMatchObject({ active: true, pro_until: until });
    const row = await env.DB.prepare('SELECT pro_until FROM entitlements WHERE user_id = ?').bind(userId).first<{ pro_until: number }>();
    expect(row?.pro_until).toBe(until * 1000);

    const free = await setup('acct-free', 0);
    const meFree = (await (await call('/api/v1/me', { headers: free.headers })).json()) as { pro: { active: boolean } | null };
    expect(meFree.pro).toMatchObject({ active: false });
  });

  it('kênh RP trả chuyển hướng ⇒ không đi theo, coi là lỗi (503 khi hết đệm), không phải miễn phí', async () => {
    const { idp, headers, userId } = await setup('redir-user');
    await env.DB.prepare('DELETE FROM entitlements WHERE user_id = ?').bind(userId).run();
    idp.redirectRp = true;
    const res = await ent(headers);
    expect(res.status).toBe(503);
    expect(await res.json()).toMatchObject({ error: 'entitlements_unavailable' });
  });

  it('Pro hết hạn ⇒ không active', async () => {
    expect(await active((await setup('expired-user', nowS() - 3600)).headers)).toBe(false);
  });

  it('chưa cấu hình khoá RP ⇒ không ai là Pro, không gọi tsudev.com', async () => {
    const { idp, headers } = await setup('no-rp-user');
    delete (env as { RP_PRIVATE_JWK?: string }).RP_PRIVATE_JWK;
    const before = idp.rpCalls;
    const body = (await (await ent(headers)).json()) as any;
    expect(body).toMatchObject({ active: false, available: false });
    expect(idp.rpCalls).toBe(before);
  });
  for (const [name, override] of [
    ['sai aud', (s: any) => s({ pro_until: nowS() + 9999, badge: 'pro', devices_30d: 1 }, { aud: 'app-khac' })],
    ['hết hạn', (s: any) => s({ pro_until: nowS() + 9999, badge: 'pro', devices_30d: 1 }, { iat: nowS() - 8 * 86400, exp: nowS() - 86400 })],
    ['sai chữ ký', (s: any) => s({ pro_until: nowS() + 9999, badge: 'pro', devices_30d: 1 }, { foreignKey: true })],
    ['sai typ', (s: any) => s({ pro_until: nowS() + 9999, badge: 'pro', devices_30d: 1 }, { typ: 'JWT' })],
    ['exp quá 7 ngày', (s: any) => s({ pro_until: nowS() + 9999, badge: 'pro', devices_30d: 1 }, { exp: nowS() + 30 * 86400 })],
  ] as const) {
    it(`JWS ${name} bị từ chối ⇒ không coi là Pro`, async () => {
      const { idp, headers, userId } = await setup(`bad-jws-${name}`);
      await env.DB.prepare('DELETE FROM entitlements WHERE user_id = ?').bind(userId).run();
      idp.jwsOverride = override as never;
      const res = await ent(headers);
      expect(res.status).toBe(503);
      expect(res.headers.get('Retry-After')).toBe('300');
    });
  }

  it('tsudev.com lỗi: còn đệm < 24 giờ ⇒ dùng đệm; hết đệm ⇒ 503 entitlements_unavailable', async () => {
    const { headers, userId } = await setup('outage-user');
    expect(await active(headers)).toBe(true);
    // tsudev.com sập (khoá RP sai ⇒ 401 invalid_client).
    const good = (env as { RP_PRIVATE_JWK?: string }).RP_PRIVATE_JWK;
    (env as { RP_PRIVATE_JWK?: string }).RP_PRIVATE_JWK = JSON.stringify({ kty: 'EC', crv: 'P-256', x: 'IELA3vloIxxB2s1JfSXdkFX3Jpp1TaUY4Cf0VucFM8Y', y: 'Qhx7koHCNs7FArdh5poFdK70yge-6Q-gsPAwoLeQOJg', d: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAE' });
    await env.DB.prepare('UPDATE entitlements SET fetched_at = ? WHERE user_id = ?').bind(Date.now() - 23 * 3600 * 1000, userId).run();
    expect(await active(headers)).toBe(true);
    await env.DB.prepare('UPDATE entitlements SET fetched_at = ? WHERE user_id = ?').bind(Date.now() - 25 * 3600 * 1000, userId).run();
    const res = await ent(headers);
    expect(res.status).toBe(503);
    expect(await res.json()).toMatchObject({ error: 'entitlements_unavailable' });
    (env as { RP_PRIVATE_JWK?: string }).RP_PRIVATE_JWK = good;
  });

  it('grant OIDC hết hạn (kênh RP 404) ⇒ dùng kênh trạng thái cho pro_until', async () => {
    const { idp, headers } = await setup('no-grant-user');
    idp.grant = false;
    const ent = await call('/api/v1/me/entitlements', { headers });
    expect(ent.status).toBe(200);
    const body = (await ent.json()) as any;
    expect(body.jws).toBeNull();
    expect(body.active).toBe(true);
    expect(idp.statusCalls).toBe(1);
  });

  it('/me/entitlements: JWS gốc + chuyển X-Tsu-Installation; client assertion đúng iss/sub/aud, jti một lần', async () => {
    const { idp, headers } = await setup('ent-user');
    const inst = 'AAAAAAAAAAAAAAAAAAAAAA';
    const res = await call('/api/v1/me/entitlements', { headers: { ...headers, 'X-Tsu-Installation': inst, 'X-Tsu-Platform': 'android' } });
    const body = (await res.json()) as any;
    expect(res.status).toBe(200);
    expect(body.jws.split('.')).toHaveLength(3);
    expect(body).toMatchObject({ active: true, badge: 'pro', devices_30d: 2, buy_url: 'https://tsudev.com/pro?app=sounddb' });
    expect(idp.lastHeaders?.get('X-Tsu-Installation')).toBe(inst);
    expect(idp.lastHeaders?.get('X-Tsu-Platform')).toBe('android');
    // Mã cài đặt sai khuôn không được chuyển đi.
    await call('/api/v1/me/entitlements', { headers: { ...headers, 'X-Tsu-Installation': 'x'.repeat(40) } });
    expect(idp.lastHeaders?.get('X-Tsu-Installation')).toBeNull();
    const jtis = idp.assertions.map((a) => a.jti);
    expect(new Set(jtis).size).toBe(jtis.length);
    for (const a of idp.assertions) expect(a).toMatchObject({ iss: 'sounddb', sub: 'sounddb', kid: 'sounddb-rp-test' });
  });

});
