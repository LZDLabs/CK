# Arquitetura do GeoBR Mod

```text
Geometry Dash + Geode
 ├─ geobr.gdps      escolhe o servidor e separa os saves
 └─ geobr.geobrmod
     ├─ hooks/        ganchos nas telas e no gameplay
     ├─ gameplay/ arrow/   física do Arrow e estado de checkpoint
     ├─ collab/ godeditor/ edição em grupo e editor no pause
     ├─ ui/           telas e componentes
     ├─ services/     rede, sessão, cache
     ├─ models/       leitura validada dos dados
     ├─ compat/ config/ integrations/ utils/
     └─ natal/ gdps/
          │ HTTPS
          ▼
      Supabase: funções SQL e Edge Functions
```

## Decisões a preservar

| Decisão | Motivo |
|---|---|
| Troca de servidor em mod separado | O jogador pode usar o GDPS sem o mod principal, e os saves não se misturam |
| Saldo, prêmio e sorteio só no servidor | O cliente pode ser modificado |
| Pedido de compra com identificador guardado até confirmar | Reconectar não cobra duas vezes |
| Lógica pura fora das telas | Física, junção de edições, rotas e texto são testados em Linux, sem o jogo |
| Requisições ligadas à vida da tela | Evita crash ao sair durante o carregamento |
| Uma linha de código por versão do GD | Os bindings e o Geode mudam entre versões |

## Limite conhecido do modelo

Eventos de gameplay são informados pelo cliente. O servidor aplica limites e evita duplicatas, mas isso não é um antitrapaça completo. Detalhes e regras do servidor estão em `SUPABASE_SETUP.md` e `GDPS.md`, no repositório privado.
