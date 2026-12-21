# Desenvolvimento de jogos

Projeto base: [template Godot](../../templates/game-godot/scripts/match_rules.gd). Aplica-se ao Knockout (Godot 4.4) e ao PulseBreak (motor próprio).

## Conceitos

- **Passo fixo**: a simulação anda em incrementos constantes e o desenho interpola. Sem isso, a física muda com o FPS.
- **Orçamento de quadro**: 16,6 ms a 60 FPS para CPU **e** GPU. Em celular, calor reduz o desempenho após minutos.
- **Servidor autoritativo**: o cliente manda intenção (entrada), o servidor simula e devolve estado.
- **Previsão e reconciliação** escondem a latência do próprio jogador; **interpolação** suaviza os outros, desenhados ~100 ms no passado.
- **Determinismo**: mesma versão + mesma entrada = mesmo resultado. Permite replay e verificação no servidor, mas exige cuidado com ponto flutuante e ordem de iteração.
- **Áudio como relógio** em jogo de ritmo: o tempo vem do dispositivo de som, nunca da soma de deltas.

## Exemplo

Passo fixo com acumulador, previsão do cliente e reconciliação:

```ts run
import assert from 'node:assert/strict';

const STEP = 1 / 30;
type Input = { seq: number; move: -1 | 0 | 1 };
type Body = { x: number };
// A MESMA função roda no cliente e no servidor.
const simulate = (b: Body, i: Input): Body => ({ x: Math.max(0, Math.min(10, b.x + i.move * 6 * STEP)) });

class FixedLoop {
  private acc = 0;
  /** Devolve quantos passos rodar e a fração para interpolar o desenho. */
  advance(delta: number): { steps: number; alpha: number } {
    this.acc += Math.min(delta, 0.25); // travou 5 s? não tente recuperar tudo ("espiral da morte")
    let steps = 0;
    while (this.acc >= STEP - 1e-9) { this.acc -= STEP; steps++; }
    return { steps, alpha: Math.max(0, this.acc) / STEP };
  }
}

class Client {
  body: Body = { x: 0 }; private pending: Input[] = []; private seq = 0;
  step(move: Input['move']): Input {
    const input = { seq: ++this.seq, move };
    this.pending.push(input);
    this.body = simulate(this.body, input); // resposta imediata
    return input;
  }
  /** Volta ao estado do servidor e reaplica o que ele ainda não processou. */
  reconcile(state: Body, lastSeq: number) {
    this.pending = this.pending.filter((i) => i.seq > lastSeq);
    this.body = this.pending.reduce(simulate, state);
  }
}

const slow = new FixedLoop(), fast = new FixedLoop();
let a = 0, b = 0;
for (let i = 0; i < 20; i++) a += slow.advance(1 / 20).steps;
for (let i = 0; i < 144; i++) b += fast.advance(1 / 144).steps;
assert.deepEqual([a, b], [30, 30]); // 20 e 144 FPS: mesma simulação
assert.ok(new FixedLoop().advance(5).steps <= 8);

const client = new Client();
const sent = [1, 1, 1, 1].map((m) => client.step(m as 1));
let server: Body = { x: 0 };
for (const input of sent.slice(0, 2)) server = simulate(server, input);
const predicted = client.body.x;
client.reconcile(server, 2);
assert.ok(Math.abs(client.body.x - predicted) < 1e-9); // previu certo: nenhum salto visível
client.reconcile({ x: 5 }, 4);                          // foi empurrado: o servidor manda
assert.equal(client.body.x, 5);
```

## Padrões recomendados

- Regras em classes puras, testadas sem engine; a cena só mostra.
- Todo minijogo cumpre a mesma interface: preparar, começar, tick, classificar, encerrar.
- **Bots usam as mesmas entradas do jogador** e servem de teste automático. Sempre identificados na tela.
- Conteúdo em dados (JSON, `Resource`), validado na carga.
- Desempenho: junte malhas estáticas por material, limite sombras e transparência, use *pool* para partículas, e recolha FPS do aparelho real.
- Economia: moeda só no servidor, histórico imutável e chances visíveis em caixas aleatórias. A Play exige mostrar as chances em itens aleatórios comprados.

### Godot em particular

- `--headless --import` antes de exportar: sem isso faltam recursos.
- `renderer/rendering_method.mobile="gl_compatibility"` alcança mais aparelhos; o Knockout trocou para ele depois de um crash.
- `_physics_process` para movimento, `_process` para visual. `multiplayer.is_server()` antes de qualquer decisão.
- RPC `any_peer`: valide `multiplayer.get_remote_sender_id()`.

## Erros comuns

- Multiplicar por `delta` a velocidade passada a `move_and_slide()`, que já aplica o tempo.
- Aceitar posição, dano ou resultado vindos do cliente.
- `lerp(a, b, 0.1)` por quadro: depende do FPS. Use `1 - exp(-k * delta)`.
- Criar e destruir nós a cada tiro.
- Medir desempenho no editor ou em desktop e concluir sobre o celular.

## Limitações

Testes headless cobrem regras, física e rede; não cobrem aparência, sensação de controle nem GPU. Reconciliação simples não trata colisão entre jogadores previstos.

## Referências

- [Fix Your Timestep](https://gafferongames.com/post/fix_your_timestep/) · [Gabriel Gambetta: multiplayer](https://www.gabrielgambetta.com/client-server-game-architecture.html)
- [Godot 4.4](https://docs.godotengine.org/en/4.4/) · [Multiplayer no Godot](https://docs.godotengine.org/en/4.4/tutorials/networking/high_level_multiplayer.html) · [Game Programming Patterns](https://gameprogrammingpatterns.com/)
