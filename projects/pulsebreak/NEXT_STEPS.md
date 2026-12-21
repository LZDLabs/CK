# Próximos passos do PulseBreak

1. **Testar em aparelho** com o [roteiro](TESTING.md). Comece por áudio e toque, que definem se o jogo funciona. Depende do dono.
2. Conferir no Supabase o que já foi implantado e aplicar o restante na ordem de `docs/SUPABASE.md`, com autorização.
3. Gerar o AAB com a **chave do dono** e enviar ao teste interno da Play.
4. Configurar produtos, conta de serviço e notificações de compra; testar compra e reembolso.
5. Criar CI com tipos, testes (PostgreSQL 16 como serviço) e build web.
6. Migrar o `vitest` para uma versão sem alertas.
7. Atualizar `RESUMO-PARA-GPT.md`, para que o próximo agente não parta de dados de outubro.

**Pronto para lançar quando:** o roteiro em aparelho passou, servidor e app usam a mesma versão do motor e uma compra de teste foi creditada e estornada corretamente.
