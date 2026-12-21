# Testes do GeoBR Mod

## Executado em 21/12/2026

| Verificação | Resultado |
|---|---|
| `tests/static_validation.py` | Passou |
| `tests/campaign_levels.py` | Passou |
| `tests/layout_bounds.py` | Passou |
| `tests/progression_layout.py` | **Falhou** na linha 36 (`main`) |
| Testes C++ em Linux: pedido da loja, Arrow, texto, collab, rotas GDPS | Todos passaram |
| Compilação Android64 da linha 2.2091 | Passou |
| Jogo em aparelho | **Não testado** |
| Compilação de Windows | **Não testada** |

A falha procura uma linha exata de código de interface. O provável é que o código tenha mudado e a verificação não, mas isso não foi confirmado: compare com o histórico antes de ajustar um dos lados.

## Como rodar

```bash
python3 tests/static_validation.py
python3 tests/layout_bounds.py
cmake -S tests -B build/tests -G Ninja && cmake --build build/tests && ctest --test-dir build/tests
```

Os testes C++ usam `matjson` 3.3.1. Os arquivos `live_*` acessam o **servidor real**: só rode com autorização e leia-os antes.

## Roteiro mínimo no aparelho

1. Abrir com e sem internet; trocar de servidor e voltar, conferindo os saves.
2. Entrar e sair rápido de cada tela durante o carregamento.
3. Arrow: chão, rampa, teto, mini, dual, checkpoint e gravidade.
4. Collab com dois aparelhos: editar, desfazer e perder a conexão.
5. Interface em tela 16:9 e em tela alongada.
6. Atualizar a partir da versão anterior, preservando os dados.
