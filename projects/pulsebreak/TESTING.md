# Testes do PulseBreak

## Executado em 21/12/2026

- `npm run typecheck`: sem erros.
- `npm test`: **281 testes passaram**, em 22 arquivos.
- Build web e build da Play: veja [build](BUILD.md).

## O que a suíte cobre

Motor e replays, campanha concluída por bot, validação de fases, perfil, editor, controles, sincronização e backend contra PostgreSQL real com as mesmas migrações.

## Outros comandos

```bash
npm run verify:sync                              # áreas × ataques da música
npm run playtest:bot -- ID_OU_ARQUIVO            # o bot joga uma fase
node tools/run.mjs tools/i18n-check.ts           # traduções
node tests/e2e/supabase-flow.cjs                 # fluxo no navegador
```

Esses quatro **não** foram executados nesta verificação; os resultados anteriores estão em `docs/TESTES.md`.

## Não testado

- **Aparelho Android real**, segundo os documentos do projeto e também nesta verificação.
- Compra, reembolso e anúncio reais.
- Backend de produção: não foi acessado.

## Roteiro mínimo no aparelho

1. Instalação limpa e atualização sobre a versão anterior.
2. Os três controles; dois dedos ao mesmo tempo; gestos do sistema nas bordas.
3. Atraso de áudio com alto-falante e com fone Bluetooth, usando a calibração.
4. Pausa por ligação, bloqueio de tela e troca de app.
5. FPS e temperatura por 15 minutos em aparelho simples.
6. Anúncio de teste, consentimento e compra com conta de teste.
