# APIs REST

## Conceitos

- **Recursos e verbos**: `GET` lê e não altera; `PUT` e `DELETE` são idempotentes; `POST` não é, a menos que você garanta.
- **Status**: 200/201/204 sucesso · 400 malformado · 401 sem identidade · 403 sem permissão · 404 · 409 conflito · 422 regra violada · 429 excesso · 5xx culpa do servidor.
- **Idempotência**: o cliente não sabe se um timeout executou. Com `Idempotency-Key` ou `request_id` único, repetir é seguro.
- **Cache**: `ETag` + `If-None-Match` economiza banda; `If-Match` evita sobrescrever edição alheia.
- **Paginação por cursor** não pula nem repete itens quando a lista muda.

## Exemplo

Cliente que repete só quando é seguro. O servidor completo está no [template backend](../../templates/backend-node/src/app.js):

```js run
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { once } from 'node:events';
import { createServer } from 'node:http';

const RETRYABLE = new Set([408, 429, 502, 503, 504]);

async function request(url, { method = 'GET', body, attempts = 4, timeoutMs = 2000, baseMs = 200 } = {}) {
  const headers = { accept: 'application/json' };
  if (body !== undefined) headers['content-type'] = 'application/json';
  // Uma chave por OPERAÇÃO, igual em todas as tentativas.
  if (method === 'POST') headers['idempotency-key'] = randomUUID();
  for (let attempt = 1; ; attempt++) {
    let response, failure;
    try {
      response = await fetch(url, { method, headers, body: JSON.stringify(body), signal: AbortSignal.timeout(timeoutMs) });
      if (response.ok) return response.status === 204 ? null : await response.json();
      failure = new Error(`HTTP ${response.status}`);
      await response.body?.cancel();
      if (!RETRYABLE.has(response.status)) throw Object.assign(failure, { final: true });
    } catch (error) {
      if (error.final) throw error;
      failure = error;
    }
    if (attempt >= attempts) throw failure;
    const asked = Number(response?.headers.get('retry-after')) * 1000;
    const backoff = Math.random() * baseMs * 2 ** attempt; // jitter: clientes não voltam todos juntos
    await new Promise((r) => setTimeout(r, asked > 0 ? Math.min(asked, 30_000) : backoff));
  }
}

let calls = 0;
const created = new Map();
const server = createServer((req, res) => {
  calls++;
  if (req.url === '/bad') return res.writeHead(422).end();
  const key = req.headers['idempotency-key'];
  if (!created.has(key)) created.set(key, { id: created.size + 1 });
  // Gravou, mas a resposta "se perdeu" nas duas primeiras vezes.
  if (calls < 3) return res.writeHead(503).end();
  res.writeHead(201, { 'content-type': 'application/json' }).end(JSON.stringify(created.get(key)));
}).listen(0, '127.0.0.1');
await once(server, 'listening');
const base = `http://127.0.0.1:${server.address().port}`;

assert.deepEqual(await request(`${base}/orders`, { method: 'POST', body: {}, baseMs: 1 }), { id: 1 });
assert.equal(calls, 3);
assert.equal(created.size, 1); // três envios, um pedido só

calls = 10;
await assert.rejects(request(`${base}/bad`, { baseMs: 1 }), /422/);
assert.equal(calls, 11); // erro definitivo não se repete
server.close();
server.closeAllConnections();
```

## Padrões recomendados

- Valide corpo, tamanho e tipo na entrada; responda erro com código estável (`invalid_points`) além do texto.
- Autorização por recurso: `WHERE id = $1 AND owner_id = $2`, não só "está logado".
- Limite de requisições por conta e por IP, com 429 e `Retry-After`.
- Evolua somando campos. Mudança incompatível vai para `/v2` ou é controlada por versão mínima.
- Descreva com OpenAPI e teste o contrato na CI.

## Erros comuns

- 200 com `{"error": …}`: quebra cache, monitoramento e clientes.
- CORS como segurança: ele protege o usuário do navegador; `curl` e apps ignoram.
- `Access-Control-Allow-Origin: *` junto com credenciais.
- Devolver a linha inteira do banco, com hash de senha ou e-mail.
- Segredo em query string: vai para logs e histórico.

## Limitações

REST puro não serve bem a tempo real (veja [WebSockets](websockets.md)) nem a telas que juntam dezenas de recursos; nesse caso avalie um endpoint agregador ou GraphQL.

## Referências

- [RFC 9110: semântica HTTP](https://www.rfc-editor.org/rfc/rfc9110) · [MDN HTTP](https://developer.mozilla.org/docs/Web/HTTP)
- [OpenAPI](https://spec.openapis.org/oas/latest.html) · [OWASP API Security Top 10](https://owasp.org/API-Security/) · [RFC 9457: Problem Details](https://www.rfc-editor.org/rfc/rfc9457)
