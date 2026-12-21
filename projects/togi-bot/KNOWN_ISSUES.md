# Problemas conhecidos do Togi Bot

Situação em 21/12/2026.

1. **Dependências sem versão fixa e sem lockfile.** Detalhes e correção em [dependências](DEPENDENCIES.md).
2. **Sem testes de comportamento.** A CI não pega erro de regra.
3. **Risco de bloqueio do número**, próprio do uso não oficial do WhatsApp.
4. **Uma só instância:** não há alta disponibilidade.
5. **Catálogo de jogos** aponta para rotas que precisam ser publicadas à parte.
6. **APK versionado no repositório** (`CNWB.apk`), que aumenta o clone. Releases do GitHub são o lugar indicado.
7. **Nome do repositório** (`Archives`) não identifica o projeto.
8. **README com nome a confirmar** nos créditos.

Os commits de novembro corrigiram a sequência de pareamento e a espera entre tentativas. Se o pareamento voltar a falhar, comece comparando com `0212812`.
