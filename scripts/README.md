# Scripts

Todos rodam a partir de qualquer pasta, aceitam `--help` e devolvem 0 só em caso de sucesso.

| Script | Função |
|---|---|
| [doctor.sh](doctor.sh) | Sistema, arquitetura, ferramentas, versões, SDKs e correções. Não altera nada |
| [validate.sh](validate.sh) | Validação completa, a mesma da CI |
| [check-secrets.sh](check-secrets.sh) | Procura credenciais sem exibi-las |
| [install/linux.sh](install/linux.sh) | Pacotes de Debian, Ubuntu e Alpine |
| [install/android-sdk.sh](install/android-sdk.sh) | SDK e NDK do Google |
| [install/geode.sh](install/geode.sh) | CLI, SDK e loader do Geode |
| [install/godot.sh](install/godot.sh) | Godot e modelos de exportação |
| [install/windows.ps1](install/windows.ps1) | Pacotes por winget. **Não testado** |

```bash
scripts/doctor.sh --profile geode --json
scripts/check-secrets.sh --path ../outro-projeto
scripts/install/linux.sh --all --dry-run
```

## Escrever um script novo

1. Carregue `lib/common.sh`, que traz `log`, `die`, `have`, `version_ge` e `fetch` com conferência de hash.
2. Coloque o uso nas primeiras linhas; `--help` as imprime.
3. Seja repetível: rodar duas vezes não pode quebrar.
4. Valide o que baixar e o que gerar.
5. Acrescente um caso em [tests/test_scripts.sh](../tests/test_scripts.sh).
