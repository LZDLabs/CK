import assert from 'node:assert/strict';
import { once } from 'node:events';
import { after, before, test } from 'node:test';
import { createApp } from '../src/app.js';
import { openDatabase } from '../src/db.js';

const token = 't'.repeat(32);
let server, db, base;

before(async () => {
  db = openDatabase(':memory:');
  server = createApp({ db, apiToken: token }).listen(0, '127.0.0.1');
  await once(server, 'listening');
  base = `http://127.0.0.1:${server.address().port}`;
});
after(() => { server.close(); server.closeAllConnections(); db.close(); });

const post = (body, headers = {}) => fetch(`${base}/scores`, {
  method: 'POST',
  headers: { 'content-type': 'application/json', authorization: `Bearer ${token}`, ...headers },
  body: typeof body === 'string' ? body : JSON.stringify(body),
});

test('health responde', async () => {
  assert.deepEqual(await (await fetch(`${base}/health`)).json(), { status: 'ok' });
});

test('repetir o requestId não duplica', async () => {
  const score = { player: 'Ana', points: 50, requestId: 'req-00000001' };
  assert.equal((await post(score)).status, 201);
  const again = await post({ ...score, points: 999 });
  assert.equal(again.status, 200);
  assert.equal((await again.json()).points, 50);
});

test('ranking vem ordenado', async () => {
  await post({ player: 'Bia', points: 80, requestId: 'req-00000002' });
  const { scores } = await (await fetch(`${base}/scores?limit=2`)).json();
  assert.deepEqual(scores.map((s) => s.player), ['Bia', 'Ana']);
});

test('recusa entrada ruim', async () => {
  const ok = { player: 'Ana', points: 1, requestId: 'req-00000003' };
  assert.equal((await post(ok, { authorization: 'Bearer errado' })).status, 401);
  assert.equal((await post({ ...ok, points: -1 })).status, 422);
  assert.equal((await post({ ...ok, player: "x'; DROP TABLE scores;--" })).status, 422);
  assert.equal((await post('{quebrado')).status, 400);
  assert.equal((await post('x', { 'content-type': 'text/plain' })).status, 415);
  assert.equal((await post(JSON.stringify({ pad: 'a'.repeat(20_000) }))).status, 413);
  assert.equal((await fetch(`${base}/scores?limit=9999`)).status, 422);
  assert.equal((await fetch(`${base}/nada`)).status, 404);
});

test('token curto impede a inicialização', () => {
  assert.throws(() => createApp({ db, apiToken: 'curto' }), /32/);
});
