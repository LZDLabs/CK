---
name: auditar-seguranca
description: Audita segredos, dependências, autorização e entradas de um projeto próprio e classifica riscos com evidência. Use antes de publicar e ao mexer em login, dinheiro ou dados.
---

# Auditar segurança

Escopo: só projetos do dono ou com autorização por escrito.

1. **Segredos**: `scripts/check-secrets.sh --path PROJETO`. Para o histórico, rode uma ferramenta como o gitleaks.
2. **Dependências**: `npm audit --omit=dev`, `pip-audit`, `osv-scanner`. Avalie se o código vulnerável é alcançável.
3. **Superfície**: liste rotas, funções SQL, Edge Functions, eventos de rede e deep links.
4. **Autorização**: para cada item, tente como anônimo, como outro usuário e como cargo menor, em ambiente de teste.
5. **Entradas**: SQL, HTML, shell, caminho, URL, tamanho, número negativo.
6. **Dinheiro e prêmio**: repetição, corrida, valor vindo do cliente.
7. **Artefato final**: `strings` no APK ou `.geode` à procura de chave que não deveria estar lá.

## Relato

Severidade, evidência, impacto e correção. Achado em projeto privado vai para o **repositório privado** ou direto ao dono, nunca para este repositório, que é público.

Achou uma credencial real: não copie o valor. Informe arquivo e linha e recomende **trocar** a chave antes de limpar o histórico.

## Pronto quando

Cada item acima tem resultado ou aparece como "não verificado". Base em [Segurança](../../knowledge/qualidade/seguranca.md).
