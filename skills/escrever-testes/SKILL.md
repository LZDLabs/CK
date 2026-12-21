---
name: escrever-testes
description: Escolhe o nível certo e escreve testes determinísticos que falham quando o comportamento quebra. Use ao implementar funcionalidade, corrigir bug ou avaliar cobertura.
---

# Escrever testes

1. Liste os comportamentos que importam: caminho feliz, limites, erros, permissão, repetição.
2. Escolha o nível mais barato que ainda pega o defeito:

| O que mudou | Teste |
|---|---|
| Regra pura | Unidade |
| Consulta, RLS, migração | PostgreSQL real descartável |
| Rota HTTP | Servidor real em porta livre |
| Fluxo crítico de tela | Um teste ponta a ponta |
| Aparência, toque, hook do jogo | Roteiro manual, declarado como manual |

3. Injete relógio, aleatório e rede. Nada de `sleep`.
4. Escreva, veja **falhar** pelo motivo certo, implemente, veja passar.
5. Quebre o código de propósito: algum teste reclama?
6. Rode a suíte inteira três vezes para achar instabilidade.

## Não faça

- Apagar, pular ou afrouxar teste para ficar verde. Se o teste está errado, explique por quê no commit.
- Declarar "testado" o que só compilou.

## Pronto quando

O relatório traz o comando, quantos passaram e o que não foi coberto. Exemplos em [Testes](../../knowledge/qualidade/testes.md).
