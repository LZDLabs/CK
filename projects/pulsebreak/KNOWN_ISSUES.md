# Problemas conhecidos do PulseBreak

Situação em 21/12/2026.

1. **Sem registro de teste em aparelho real.** Toque, latência de áudio, FPS, anúncios e compras são o maior risco.
2. **Documentação interna com datas misturadas.** `RESUMO-PARA-GPT.md` descreve outubro; os commits vão até 13/12/2026. Versão, número de testes e nomes, como RATE que virou ELO, mudaram depois. Confie no código e no histórico.
3. **Implantação no servidor pode estar atrás do código.** Os documentos listam migrações e funções aguardando o dono. Confirme no painel do Supabase antes de lançar.
4. **Alerta de segurança em dependência de desenvolvimento** (`vitest` 3.2.7). Veja [dependências](DEPENDENCIES.md).
5. **Não há CI.** Nenhum workflow roda os testes a cada push.
6. **Branch de trabalho** chama-se `pulsebreak-1.0.1`, mas a versão do Android é 1.0.0.2. O nome não indica a versão.
7. **Limitações de produto já aceitas:** avisos sociais só dentro do app; projetos na nuvem não levam áudio nem imagens.

Falha de segurança não se registra aqui: use o repositório privado.
