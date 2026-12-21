# Fluxo de recuperação de projeto

Para projeto parado, máquina perdida, fonte incompleta ou agente novo sem contexto.

## 1. Preserve antes de mexer

```bash
git clone --mirror URL copia.git && git -C copia.git bundle create ../copia.bundle --all
sha256sum artefato-publicado
```

Não rode `git clean`, `gc --prune` nem `reset --hard` antes da cópia.

## 2. Descubra o estado real

1. Branches por data: `git for-each-ref --sort=-committerdate refs/remotes --format='%(committerdate:short) %(refname:short)'`.
2. Versão em cada branch e versão **publicada**. Batem?
3. Commits soltos: `git reflog` e `git fsck --lost-found` na máquina original.
4. O que os documentos dizem × o que o código faz.

## 3. Reconstrua o ambiente

`scripts/doctor.sh`, versões do `ENVIRONMENT.md` e um build **sem mudança nenhuma**. Compare tamanho, versão e símbolos com o publicado.

## 4. Fonte perdida

- Procure em outros computadores, no Drive, em artefatos de CI e em pacotes de fonte enviados.
- O binário publicado ajuda a **comparar** (cadeias, símbolos, recursos), mas não devolve o código.
- Refazer mudanças a partir do changelog é possível; marque como reconstrução e teste cada item.

## 5. Estabilize

Tag no ponto conhecido, CI mínima, `KNOWN_ISSUES` e `NEXT_STEPS` atualizados. Só então volte a desenvolver.

## Pontos de parada

Segredo ou conta perdidos, dados de produção ausentes e escolha de qual versão é a verdadeira: o dono decide.
