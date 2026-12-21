# Fluxo de desenvolvimento

```text
pedido → entender → linha de base → branch → implementar → verificar → revisar → integrar → registrar
```

1. **Entender.** Leia os documentos do projeto em `projects/`. Escreva o critério de pronto.
2. **Linha de base.** `scripts/doctor.sh`, build e testes na branch atual. Falhas antigas ficam anotadas.
3. **Branch.** `git switch -c tipo/assunto-curto` a partir da branch certa. No GeoBR, a certa depende da versão do jogo.
4. **Implementar** em passos que compilam, com o papel [Coding](../agents/coding.md).
5. **Verificar.** Testes do projeto, análise estática e o caso real mais próximo possível.
6. **Revisar** o próprio diff com o papel [Reviewer](../agents/reviewer.md).
7. **Integrar.** Commit, push e pull request **se o dono pedir**.
8. **Registrar.** `CHANGELOG`, `KNOWN_ISSUES` e `NEXT_STEPS`.

## Pontos de parada

- O pedido contradiz uma decisão registrada.
- Falta acesso, chave ou aparelho sem o qual o resultado não vale.
- É preciso migrar dados reais, gastar dinheiro ou publicar.
- A mudança ficou muito maior que o pedido.

## Tamanho

Se o diff passa de algumas centenas de linhas de lógica, divida: primeiro a refatoração sem mudança de comportamento, depois a funcionalidade.
