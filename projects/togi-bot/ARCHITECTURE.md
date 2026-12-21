# Arquitetura do Togi Bot

```text
src/bootstrap.js ─► src/index.js ─► conexão Baileys ─► mensagem
                                          │
          carregador ◄─ src/commands/<categoria>/*.js
                                          │
   src/services (IA, mídia, música) · src/database (SQLite, WAL) · src/utils
                                          │ opcional
                                       Supabase
```

## Decisões a preservar

| Decisão | Motivo |
|---|---|
| Um arquivo por comando, com carga automática | Acrescentar comando não altera o núcleo |
| Adaptador em `vendor/` que oferece a API do `better-sqlite3` sobre `node:sqlite` | Dispensa compilar módulo nativo |
| SQLite em modo WAL, em volume persistente | Leitura durante escrita; sobrevive a reinício |
| **Uma única instância** | Duas com a mesma sessão se desconectam e corrompem as chaves |
| Pedido de pareamento só depois que o socket inicia a conexão | Correção de 11/2026: antes o código era recusado |
| Espera crescente ao reconectar | Evita bloqueio por excesso de tentativas |

O volume guarda **banco e sessão**. Perder o volume obriga a parear de novo e, sem Supabase, apaga a economia.
