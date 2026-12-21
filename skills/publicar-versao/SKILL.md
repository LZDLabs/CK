---
name: publicar-versao
description: Prepara uma versão publicável com número, changelog, artefato rastreável ao commit, hash e plano de retorno. Use antes de lançar app, mod, site ou servidor.
---

# Publicar uma versão

1. Árvore limpa e enviada: `git status --short` vazio. **O commit do build precisa estar no remoto.**
2. Ajuste a versão em **todos** os lugares do projeto (veja o `BUILD.md` dele) e o changelog.
3. `scripts/check-secrets.sh --path PROJETO` e a suíte de testes completa.
4. Compile uma vez, a partir da tag. Valide com `build-system/verify-artifact.sh`.
5. Gere hashes: `build-system/package.sh PASTA nome-1.2.0`.
6. Anote na publicação: versão, commit, hash, ambiente e o que **não** foi testado.
7. Publicar em loja, site ou canal é ação externa: peça confirmação ao dono.
8. Comece pequeno (teste interno, porcentagem) e acompanhe crashes.
9. Tenha a volta pronta: site e servidor voltam ao artefato anterior; app e mod exigem versão nova mais alta.

## Ordem quando há backend

Migração compatível → servidor → cliente → remoção do antigo só quando ninguém mais usa.

## Pronto quando

Outra pessoa consegue ir do artefato publicado ao commit e recompilar. O histórico do GeoBR mostra o custo de pular isso: veja [problemas conhecidos](../../projects/geobr-mod/KNOWN_ISSUES.md).
