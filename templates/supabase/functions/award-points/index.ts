// Edge Function: um servidor de jogo confiável credita pontos.
// Deploy: supabase functions deploy award-points --no-verify-jwt
//   (sem JWT de propósito: quem chama é um servidor, autenticado por x-server-key)
// Segredo: supabase secrets set GAME_SERVER_KEY_SHA256=<sha256 em hex da chave>
import { createClient } from 'npm:@supabase/supabase-js@2';

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const json = (status: number, body: unknown) => Response.json(body, { status });

async function sha256(text: string): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text)));
}

/** Compara sem parar no primeiro byte diferente. */
function sameBytes(a: Uint8Array, hex: string): boolean {
  if (!/^[0-9a-f]{64}$/i.test(hex)) return false;
  let diff = 0;
  for (let i = 0; i < 32; i++) diff |= a[i] ^ parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  return diff === 0;
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json(405, { error: 'method_not_allowed' });
  const key = req.headers.get('x-server-key') ?? '';
  if (!sameBytes(await sha256(key), Deno.env.get('GAME_SERVER_KEY_SHA256') ?? '')) return json(401, { error: 'unauthorized' });

  const body = await req.json().catch(() => null);
  const { userId, amount, reason, requestId } = body ?? {};
  if (!UUID.test(userId) || !UUID.test(requestId) || !Number.isSafeInteger(amount) || amount < 1 || amount > 1000
    || typeof reason !== 'string' || reason.length < 1 || reason.length > 64) return json(422, { error: 'invalid_body' });

  // A service_role existe só aqui, no servidor; ela ignora RLS.
  const admin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, {
    auth: { persistSession: false },
  });
  const { data, error } = await admin.rpc('award_points', {
    p_user: userId, p_amount: amount, p_reason: reason, p_request: requestId,
  });
  if (error) {
    console.error(error.code, error.message); // o detalhe fica no log, não na resposta
    return json(error.code === '22023' ? 409 : 500, { error: error.code === '22023' ? 'request_id_reused' : 'internal_error' });
  }
  return json(200, { points: data });
});
