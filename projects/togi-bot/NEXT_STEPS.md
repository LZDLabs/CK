# Próximos passos do Togi Bot

1. Fixar versões e versionar o `package-lock.json`, em Node 24.
2. Trocar `npm install` por `npm ci` no Dockerfile e na CI.
3. Testar as regras de economia e de permissão com `node:test`.
4. Automatizar cópia do volume e **ensaiar a restauração**.
5. Conferir a tabela de [motivos de desconexão](../../knowledge/aplicacoes/bots-whatsapp.md) contra o código: sessão substituída não deve reconectar.
6. Mover o APK para uma Release.
7. Planejar a migração para o Baileys 7 em branch separada, com número de teste.

**Pronto quando** (itens 1 a 3): um clone limpo instala sempre as mesmas versões, e a CI falha se um saldo puder ficar negativo.
