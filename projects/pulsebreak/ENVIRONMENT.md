# Ambiente do PulseBreak

| Ferramenta | Versão |
|---|---|
| Node.js | 22 |
| JDK | 17 ou superior (21 usado no teste) |
| Android SDK | API 36, build-tools 36.0.0; `minSdk` 24 |
| PostgreSQL | 16, para os testes de backend |
| Chromium | Para os testes no navegador, com Playwright |

```bash
scripts/install/linux.sh --jdk
scripts/install/android-sdk.sh
scripts/doctor.sh --profile android
sudo apt-get install postgresql-16     # usado pela suíte de testes
```

## Credenciais

- **No cliente:** URL do Supabase e chave publicável.
- **Só no servidor:** chave secreta do Supabase e conta de serviço do Google.
- **Só com o dono:** keystore de upload e senhas. Não está no repositório.

A documentação antiga do projeto diz que o ambiente em nuvem não alcança `dl.google.com`. Em 21/12/2026 isso já funcionava, e o build da Play Store foi concluído.
