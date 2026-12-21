import { createHash, timingSafeEqual } from 'node:crypto';
import { createServer } from 'node:http';

const MAX_BODY = 16 * 1024;

class HttpError extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
    this.code = code;
  }
}

const digest = (text) => createHash('sha256').update(text).digest();

async function readJson(req) {
  if (!/^application\/json\b/i.test(req.headers['content-type'] ?? '')) throw new HttpError(415, 'json_required');
  const chunks = [];
  let size = 0;
  for await (const chunk of req) {
    size += chunk.length;
    if (size > MAX_BODY) throw new HttpError(413, 'body_too_large');
    chunks.push(chunk);
  }
  try {
    return JSON.parse(Buffer.concat(chunks).toString('utf8'));
  } catch {
    throw new HttpError(400, 'invalid_json');
  }
}

function parseScore(body) {
  const { player, points, requestId } = body ?? {};
  if (typeof player !== 'string' || !/^[\p{L}\p{N}_-]{1,24}$/u.test(player)) throw new HttpError(422, 'invalid_player');
  if (!Number.isInteger(points) || points < 0 || points > 1_000_000) throw new HttpError(422, 'invalid_points');
  if (typeof requestId !== 'string' || !/^[\w-]{8,64}$/.test(requestId)) throw new HttpError(422, 'invalid_request_id');
  return { player, points, requestId };
}

/** Recebe as dependências prontas: os testes usam banco em memória e porta livre. */
export function createApp({ db, apiToken, log = console }) {
  if (!apiToken || apiToken.length < 32) throw new Error('API_TOKEN precisa de pelo menos 32 caracteres');
  const expected = digest(apiToken);
  const insert = db.prepare(
    'INSERT INTO scores (player, points, request_id) VALUES (?, ?, ?) ON CONFLICT (request_id) DO NOTHING',
  );
  const byRequest = db.prepare('SELECT id, player, points FROM scores WHERE request_id = ?');
  const top = db.prepare('SELECT player, points FROM scores ORDER BY points DESC, id LIMIT ?');

  function requireToken(req) {
    const token = /^Bearer (.+)$/.exec(req.headers.authorization ?? '')?.[1] ?? '';
    // Comparar hashes iguala os tamanhos, e timingSafeEqual não vaza a posição do erro.
    if (!timingSafeEqual(digest(token), expected)) throw new HttpError(401, 'unauthorized');
  }

  async function route(req) {
    const url = new URL(req.url, 'http://localhost');
    switch (`${req.method} ${url.pathname}`) {
      case 'GET /health':
        return [200, { status: 'ok' }];
      case 'GET /scores': {
        const limit = Number(url.searchParams.get('limit') ?? 10);
        if (!Number.isInteger(limit) || limit < 1 || limit > 100) throw new HttpError(422, 'invalid_limit');
        return [200, { scores: top.all(limit) }];
      }
      case 'POST /scores': {
        requireToken(req);
        const { player, points, requestId } = parseScore(await readJson(req));
        const { changes } = insert.run(player, points, requestId);
        // Repetir o mesmo requestId (rede caiu, cliente reenviou) não duplica pontos.
        return [changes ? 201 : 200, byRequest.get(requestId)];
      }
      default:
        throw new HttpError(404, 'not_found');
    }
  }

  return createServer({ requestTimeout: 10_000, headersTimeout: 5_000 }, async (req, res) => {
    let status, body;
    try {
      [status, body] = await route(req);
    } catch (error) {
      status = error instanceof HttpError ? error.status : 500;
      body = { error: error instanceof HttpError ? error.code : 'internal_error' };
      if (status === 500) log.error(error);
    }
    res.writeHead(status, {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
      'x-content-type-options': 'nosniff',
      // O corpo recusado não foi lido até o fim: a conexão não pode ser reutilizada.
      ...(status === 413 ? { connection: 'close' } : {}),
    });
    res.end(JSON.stringify(body));
  });
}
