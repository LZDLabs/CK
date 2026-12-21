# Backend

## Conceitos

- **Processo sem estado**: sessão e arquivos ficam fora, então dá para reiniciar e duplicar. Exceções, como o Togi Bot com SQLite e sessão local, rodam em **uma** instância com volume persistente.
- **Autenticação** (quem é) × **autorização** (o que pode). A segunda é checada em cada operação.
- **Trabalho demorado vai para fila**, e a resposta sai logo.
- **Observabilidade**: logs estruturados, métricas (taxa, erros, duração) e rastreamento com ID por requisição.
- **Configuração por ambiente**, validada na partida: falhar cedo é melhor que falhar às 3 h da manhã.

## Exemplo

Fila durável em SQLite, com reserva, repetição e recuperação de trabalhador que morreu:

```js run
import assert from 'node:assert/strict';
import { DatabaseSync } from 'node:sqlite';

const db = new DatabaseSync(':memory:');
db.exec(`CREATE TABLE jobs (
  id INTEGER PRIMARY KEY, kind TEXT NOT NULL, payload TEXT NOT NULL,
  dedupe TEXT UNIQUE,                       -- enfileirar duas vezes não duplica
  attempts INTEGER NOT NULL DEFAULT 0,
  run_at INTEGER NOT NULL,                  -- também é o fim da reserva
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','done','failed')), error TEXT
) STRICT; CREATE INDEX jobs_ready ON jobs (status, run_at);`);

const MAX_ATTEMPTS = 3, LEASE_MS = 60_000;
const enqueue = (kind, payload, dedupe, now) => db.prepare(
  'INSERT INTO jobs (kind, payload, dedupe, run_at) VALUES (?, ?, ?, ?) ON CONFLICT (dedupe) DO NOTHING',
).run(kind, JSON.stringify(payload), dedupe, now).changes === 1;

// Reservar é UM comando: dois processos não pegam o mesmo trabalho.
const claim = (now) => db.prepare(`UPDATE jobs SET attempts = attempts + 1, run_at = ?
  WHERE id = (SELECT id FROM jobs WHERE status = 'pending' AND run_at <= ? ORDER BY run_at, id LIMIT 1)
  RETURNING *`).get(now + LEASE_MS, now);

async function work(handlers, now) {
  const job = claim(now);
  if (!job) return false;
  try {
    await handlers[job.kind](JSON.parse(job.payload));
    db.prepare("UPDATE jobs SET status = 'done' WHERE id = ?").run(job.id);
  } catch (error) {
    const dead = job.attempts >= MAX_ATTEMPTS;
    db.prepare('UPDATE jobs SET status = ?, error = ?, run_at = ? WHERE id = ?')
      .run(dead ? 'failed' : 'pending', String(error.message), now + 1000 * 2 ** job.attempts, job.id);
  }
  return true;
}

let sent = 0;
const handlers = { mail: async () => { if (++sent === 1) throw new Error('SMTP fora'); }, bad: async () => { throw new Error('sempre'); } };
assert.equal(enqueue('mail', { to: 'x' }, 'boas-vindas:1', 0), true);
assert.equal(enqueue('mail', { to: 'x' }, 'boas-vindas:1', 0), false);
assert.equal(await work(handlers, 0), true);      // falha e reagenda
assert.equal(await work(handlers, 1000), false);  // ainda não é hora
assert.equal(await work(handlers, 2000), true);
assert.equal(sent, 2);

enqueue('bad', {}, null, 10_000);
for (let t = 10_000; t < 60_000; t += 1000) await work(handlers, t);
assert.deepEqual({ ...db.prepare("SELECT status, attempts FROM jobs WHERE kind = 'bad'").get() }, { status: 'failed', attempts: 3 });

enqueue('mail', {}, null, 100_000);
claim(100_000);                                   // o processo morre aqui
assert.equal(claim(100_001), undefined);          // reservado
assert.ok(claim(100_000 + LEASE_MS));             // a reserva venceu: outro assume
db.close();
```

## Padrões recomendados

- Senhas com Argon2id ou scrypt; de preferência, use o serviço de autenticação da plataforma.
- `/health` (processo vivo) separado de `/ready` (dependências prontas).
- Timeout em toda chamada externa e no próprio servidor HTTP.
- Encerramento limpo no SIGTERM: veja [server.js](../../templates/backend-node/src/server.js).
- Log em JSON sem token, senha, corpo completo ou número de telefone.

## Erros comuns

- Enviar e-mail ou mensagem dentro da transação do banco.
- Consulta N+1: uma por item da lista. Use `JOIN` ou `WHERE id = ANY($1)`.
- Pool de conexões maior que o limite do banco, sobretudo em *serverless*. No Supabase, use o *pooler*.
- Tarefa agendada em cada réplica, rodando em dobro.
- Capturar o erro, registrar e responder 200.

## Limitações

A fila acima serve a uma máquina. Com várias, use PostgreSQL (`FOR UPDATE SKIP LOCKED`) ou um serviço de filas. A reserva pode vencer com o trabalho ainda rodando, então o tratador precisa ser idempotente.

## Referências

- [Node.js: boas práticas de segurança](https://nodejs.org/en/learn/getting-started/security-best-practices) · [FastAPI](https://fastapi.tiangolo.com/)
- [OpenTelemetry](https://opentelemetry.io/docs/) · [OWASP Password Storage](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html) · [SELECT … SKIP LOCKED](https://www.postgresql.org/docs/current/sql-select.html)
