# Bots de WhatsApp com Baileys

Como estruturar um bot de WhatsApp em Node.js e os riscos de usar um cliente não oficial.

## Conceitos

- **Baileys** implementa o protocolo do WhatsApp Web por WebSocket. **Não é API oficial**: pode quebrar sem aviso e o número pode ser banido. Para uso comercial, avalie a WhatsApp Business Platform.
- **Sessão** = credenciais em disco (`useMultiFileAuthState`). Quem copia a pasta controla a conta. Trate como senha.
- **Identificadores (JID)**: `…@s.whatsapp.net` (número), `…@g.us` (grupo) e `…@lid` (ID que oculta o número). O mesmo usuário pode aparecer como número ou LID.
- **Uma instância por sessão**: duas ao mesmo tempo se derrubam e corrompem as chaves.
- **Eventos repetem**: ao reconectar chegam mensagens antigas. Processe com idempotência.

## Exemplo

Roteador de comandos com permissão, limite de uso e descarte de repetidas, independente do Baileys:

```js run
import assert from 'node:assert/strict';

const LEVEL = { user: 0, admin: 1, owner: 2 };

function createRouter({ prefix = '.', cooldownMs = 1000, now = Date.now, maxSeen = 1000 } = {}) {
  const commands = new Map(), seen = new Set(), last = new Map();
  return {
    add(command) {
      for (const name of [command.name, ...(command.aliases ?? [])]) {
        // Falha na partida, em vez de um comando sobrescrever outro em silêncio.
        if (commands.has(name)) throw new Error(`comando duplicado: ${name}`);
        commands.set(name, command);
      }
    },
    async handle({ id, sender, level = 'user', text }) {
      if (!text.startsWith(prefix)) return 'ignored';
      if (seen.has(id)) return 'duplicate';
      seen.add(id);
      if (seen.size > maxSeen) seen.delete(seen.values().next().value); // o mais antigo
      const [name = '', ...args] = text.slice(prefix.length).trim().split(/\s+/);
      const command = commands.get(name.toLowerCase());
      if (!command) return 'unknown';
      if (LEVEL[level] < LEVEL[command.level ?? 'user']) return 'forbidden';
      const t = now();
      if (t - (last.get(sender) ?? -Infinity) < cooldownMs) return 'cooldown';
      last.set(sender, t);
      try {
        return { reply: await command.run({ sender, args }) };
      } catch (error) {
        // Um comando com defeito não derruba o bot nem vaza detalhes no grupo.
        console.error(`[${command.name}]`, error.message);
        return 'error';
      }
    },
  };
}

let clock = 0;
const bot = createRouter({ now: () => clock });
bot.add({ name: 'ping', aliases: ['p'], run: () => 'Pong!' });
bot.add({ name: 'kick', level: 'admin', run: ({ args }) => `removido ${args[0]}` });
assert.throws(() => bot.add({ name: 'p', run() {} }), /duplicado/);

assert.deepEqual(await bot.handle({ id: '1', sender: 'a', text: '.P' }), { reply: 'Pong!' });
assert.equal(await bot.handle({ id: '1', sender: 'a', text: '.p' }), 'duplicate');
assert.equal(await bot.handle({ id: '2', sender: 'a', text: '.p' }), 'cooldown');
assert.equal(await bot.handle({ id: '3', sender: 'b', text: '.kick x' }), 'forbidden');
assert.deepEqual(await bot.handle({ id: '4', sender: 'c', level: 'admin', text: '.kick x' }), { reply: 'removido x' });
assert.equal(await bot.handle({ id: '5', sender: 'a', text: 'oi' }), 'ignored');
```

Decisão ao cair a conexão:

| `statusCode` (`DisconnectReason`) | Ação |
|---|---|
| `restartRequired` (515) | Reconectar já; é normal logo após parear |
| `connectionClosed`, `connectionLost`, `timedOut` | Reconectar com espera crescente e sorteio |
| `connectionReplaced` (440) | **Parar**: há outra instância com a mesma sessão |
| `loggedOut` (401) | Parar, arquivar a sessão e pedir novo pareamento |

## Padrões recomendados

- Cache de metadados de grupo: consultá-los a cada mensagem leva a limite de uso.
- Fila de envio com intervalo por conversa; nada de disparo em massa.
- Mídia: limite de tamanho **antes** de baixar, processamento fora do laço principal, `ffmpeg` com tempo máximo.
- Fixe a versão do Baileys e leia as notas antes de subir.
- Registre ID e tipo da mensagem, não o conteúdo nem o telefone completo.

## Erros comuns

- Apagar a sessão em qualquer erro e obrigar a parear de novo.
- Comparar JID por texto sem normalizar `:dispositivo` e LID.
- `process.on('uncaughtException')` que continua como se nada fosse: o estado pode estar corrompido.
- Passar texto do usuário para o `yt-dlp` ou `ffmpeg` via shell.
- Rodar duas réplicas na hospedagem.

## Limitações

Testar de verdade exige um número real e pareamento, o que não foi feito aqui. Automação não oficial contraria os termos do WhatsApp; o risco é do dono do número.

## Referências

- [Baileys](https://github.com/WhiskeySockets/Baileys) · [Documentação](https://baileys.wiki/)
- [WhatsApp Business Platform (oficial)](https://developers.facebook.com/docs/whatsapp) · [Termos do WhatsApp](https://www.whatsapp.com/legal/terms-of-service)
- [node:sqlite](https://nodejs.org/docs/latest-v24.x/api/sqlite.html)
