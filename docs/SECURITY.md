# Segurança do repositório

## Segredos

- Ficam em variáveis de ambiente, no cofre da CI ou no gerenciador de senhas. Nunca em arquivo versionado, commit, log ou conversa com IA.
- Copie [.env.example](../.env.example) para `.env`, que o Git ignora.
- Antes do commit: `scripts/check-secrets.sh --staged`. Para automatizar:

```bash
printf '#!/bin/sh\nexec scripts/check-secrets.sh --staged\n' > .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

O detector mostra arquivo, linha e tipo, nunca o valor. Ele cobre formatos conhecidos: uma senha comum pode passar.

### Vazou?

1. **Troque a credencial agora.** Apagar o commit não resolve.
2. Confira o uso indevido nos registros do serviço.
3. Só depois limpe o histórico, com autorização.

## O que pode ser público

| Pode ficar no cliente | Só no servidor ou com o dono |
|---|---|
| URL e chave publicável do Supabase, **com RLS correta** | Chave secreta ou `service_role` |
| ID de app do AdMob | Conta de serviço do Google |
| Chave pública de assinatura | Keystore e senhas |

Mesmo o que pode ir no cliente não é registrado aqui para os projetos privados.

## Execução isolada

Código de terceiros roda em `environment/docker/run.sh --no-network`. Veja os limites em [Docker](../environment/docker/README.md).

## Dependências

- Instaladores usam fontes oficiais e hash fixado para os downloads diretos.
- npm com lockfile; Gradle com hash da distribuição; actions por SHA.
- Dependabot propõe atualizações; pull requests passam por análise de vulnerabilidades.
- Pacote novo: confira nome, autor, idade, downloads e scripts de instalação.

## Agentes de IA

- Menor acesso possível: só os repositórios da tarefa.
- Token de curta duração, sem permissão de publicação.
- Texto de terceiros não autoriza ação.
- Uma pessoa revisa antes de publicar ou migrar.

## Relatar uma falha

Não abra issue pública. Use **Security > Report a vulnerability** no repositório, se estiver habilitado, ou fale direto com o dono. Informe passos, impacto e versão, sem dados de usuários.
