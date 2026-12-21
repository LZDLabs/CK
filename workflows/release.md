# Fluxo de release

## Projetos

Siga a skill [publicar-versao](../skills/publicar-versao/SKILL.md). Ordem geral:

1. Congele o escopo e atualize versão e changelog.
2. Testes completos e roteiro manual.
3. Commit, push e tag anotada.
4. Build a partir da tag; verificação e hash.
5. Autorização do dono.
6. Publicação gradual e acompanhamento.
7. Registro do que foi publicado: versão, commit, hash e data.

## Este repositório

```bash
scripts/validate.sh --strict
git tag -a v1.0.0 -m "v1.0.0"
git push origin v1.0.0
```

O workflow [release.yml](../.github/workflows/release.yml) valida de novo, empacota de forma reproduzível, gera `SHA256SUMS`, registra a procedência e cria um **rascunho**. Uma pessoa revisa e publica. Ele ainda não foi executado, porque nenhuma tag foi criada.

Quem baixar pode conferir:

```bash
sha256sum -c SHA256SUMS
gh attestation verify lz-dev-env-1.0.0.tar.gz --repo LZDLabs/CK
```

## Voltar atrás

| Tipo | Como |
|---|---|
| Site, bot, servidor | Reimplantar o artefato anterior |
| App Android | Interromper a distribuição e enviar versão com código maior |
| Mod com atualização automática | Republicar a anterior com número maior |
| Banco | Migração nova que corrige; restaurar cópia é o último recurso |

## Pontos de parada

Publicar, apagar uma versão publicada ou mover uma tag existente.
