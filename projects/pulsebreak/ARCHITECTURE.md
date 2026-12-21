# Arquitetura do PulseBreak

```text
Android (Java): WebView, anúncios, compras, arquivos, vibração
   └─ App web (Preact + Canvas)
        ├─ motor determinístico ──────────────┐ mesmo código
        ├─ telas, editor, áudio, traduções    │
        └─ cliente da comunidade              │
              │ HTTPS                         │
              ▼                               ▼
        Supabase: funções SQL · Edge Function `verify`
```

O jogador envia o **replay**, não o resultado. O servidor simula de novo com o mesmo motor e só então registra a conclusão ou aceita a publicação da fase.

## Decisões a preservar

| Decisão | Motivo |
|---|---|
| Motor determinístico e versionado | Permite verificação no servidor; mudança de regra exige nova versão do motor |
| Hash separado para jogabilidade e metadados | Mudar o título não invalida conclusões |
| Nenhuma escrita direta nas tabelas | Tudo passa por funções que conferem sessão e permissão |
| Saldo e histórico só no servidor | Cliente não é confiável |
| Compra conferida na API do Google antes do crédito | Evita recibo falso |
| Progresso junta pelo maior valor; ajustes, pelo mais recente | Sincroniza aparelhos sem apagar conquistas |
| Conclusões sem internet ficam em fila | O jogo funciona off-line |
| Itens pagos só visuais | Não vende vantagem |

## Ordem de implantação

Motor novo no app e no servidor precisam combinar. Publique primeiro o verificador compatível e depois o app; o contrário faz o servidor recusar os envios.
