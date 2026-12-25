import { createExecutionContext, env, waitOnExecutionContext } from 'cloudflare:test';

import worker from '../src/index';

export async function call(path: string, init: RequestInit = {}, origin = 'https://sound.tsumind.com') {
  const ctx = createExecutionContext();
  const res = await worker.fetch(new Request(`${origin}${path}`, { ...init, redirect: 'manual' }), env, ctx);
  await waitOnExecutionContext(ctx);
  return res;
}
