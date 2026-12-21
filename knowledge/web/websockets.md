# WebSockets

Canal bidirecional sobre uma conexão. Usado pelo Supabase Realtime e pela conexão do Baileys com o WhatsApp.

## Conceitos

- Começa como HTTP (`Upgrade: websocket`) e vira um protocolo de quadros. Em produção, sempre `wss://`.
- **Não há garantia além da conexão**: caiu, perdeu. Reenvio e ordem entre conexões são problema da aplicação.
- **Conexão morta em silêncio**: NAT e celular derrubam sem avisar. *Heartbeat* é obrigatório.
- **Backpressure**: cliente lento acumula mensagens na memória do servidor (`bufferedAmount`).
- **Alternativas**: SSE para mão única com reconexão pronta; UDP ou ENet para jogo de ação, em que o quadro velho não interessa; *polling* para algo que muda a cada minuto.

## Exemplo

A parte que mais falha é a retomada depois da queda. Esta lógica independe da biblioteca:

```js run
import assert from 'node:assert/strict';

/** Servidor: numera e guarda as últimas mensagens para quem voltar. */
class Channel {
  #log = []; #seq = 0; #limit; #clients = new Set();
  constructor(limit) { this.#limit = limit; }
  publish(data) {
    const message = { seq: ++this.#seq, data };
    this.#log.push(message);
    if (this.#log.length > this.#limit) this.#log.shift();
    for (const send of this.#clients) send(message);
  }
  /** `after` = último seq recebido. Se o buraco for grande demais, manda o estado completo. */
  join(send, after, snapshot) {
    const oldest = this.#log[0]?.seq ?? this.#seq + 1;
    if (after === undefined || after < oldest - 1) send({ seq: this.#seq, snapshot: snapshot() });
    else this.#log.filter((m) => m.seq > after).forEach(send);
    this.#clients.add(send);
    return () => this.#clients.delete(send);
  }
}

/** Cliente: ignora repetidas e percebe buracos. */
class Receiver {
  seq; items = []; gaps = 0;
  receive = (m) => {
    if ('snapshot' in m) { this.items = [...m.snapshot]; this.seq = m.seq; return; }
    if (m.seq <= this.seq) return;
    if (m.seq !== this.seq + 1) this.gaps++; // aqui o cliente real reconecta
    this.items.push(m.data); this.seq = m.seq;
  };
}

/** Espera antes de reconectar: exponencial, com teto e sorteio. */
const reconnectDelay = (attempt, random = Math.random) => Math.min(30_000, 500 * 2 ** attempt) * (0.5 + random() / 2);

const all = [];
const channel = new Channel(3);
const say = (x) => { all.push(x); channel.publish(x); };
const client = new Receiver();

let leave = channel.join(client.receive, client.seq, () => all);
say('a'); say('b');
leave();                                   // queda curta
say('c'); say('d');
leave = channel.join(client.receive, client.seq, () => all);
assert.deepEqual(client.items, ['a', 'b', 'c', 'd']);
client.receive({ seq: 4, data: 'd' });     // repetida
assert.equal(client.items.length, 4);
leave();                                   // queda longa: passou do limite guardado
for (const x of 'efghi') say(x);
channel.join(client.receive, client.seq, () => all);
assert.deepEqual(client.items, all);
assert.equal(client.gaps, 0);

assert.equal(reconnectDelay(0, () => 1), 500);
assert.equal(reconnectDelay(20, () => 1), 30_000);
```

## Padrões recomendados

- Autentique no início com token curto e **revalide**: banimento e logout precisam derrubar a conexão.
- Valide cada mensagem como se fosse uma requisição HTTP: tipo, tamanho, permissão, frequência.
- `ping` a cada 20–30 s; sem `pong`, encerre dos dois lados.
- Limite de tamanho por mensagem e de buffer por cliente; estourou, desconecte.
- Vários servidores precisam de um barramento (Redis, `LISTEN/NOTIFY`) e de drenagem no deploy.
- Confira o cabeçalho `Origin`: navegadores não aplicam CORS a WebSocket.

## Erros comuns

- Reconectar em laço sem espera: ao voltar, o servidor cai de novo.
- Registrar os *listeners* outra vez a cada reconexão e processar em dobro.
- Tratar toda queda igual: no Baileys, `loggedOut` exige novo pareamento, não reconexão.
- Token na URL, que aparece nos logs do proxy.

## Limitações

TCP bloqueia a fila inteira quando perde um pacote, o que é ruim para posição de jogador em tempo real. Alguns proxies corporativos cortam conexões longas; tenha *polling* como reserva se isso importar.

## Referências

- [RFC 6455](https://www.rfc-editor.org/rfc/rfc6455) · [MDN WebSocket](https://developer.mozilla.org/docs/Web/API/WebSocket)
- [Supabase Realtime](https://supabase.com/docs/guides/realtime) · [ws para Node](https://github.com/websockets/ws) · [MDN Server-sent events](https://developer.mozilla.org/docs/Web/API/Server-sent_events)
