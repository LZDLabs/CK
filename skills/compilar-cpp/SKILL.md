---
name: compilar-cpp
description: Compila, testa e instala projetos C e C++ com CMake neste ambiente, com GCC ou Clang, biblioteca estática ou compartilhada e sanitizers. Use ao criar ou corrigir builds nativos.
---

# Compilar C e C++

1. `scripts/doctor.sh --profile cpp`. Corrija o que aparecer como erro.
2. Build normal: `build-system/cpp.sh PROJETO`.
3. Antes de concluir uma mudança em C++, rode também:

```bash
build-system/cpp.sh PROJETO --sanitize address            # memória e comportamento indefinido
build-system/cpp.sh PROJETO --compiler clang --sanitize thread   # se há threads
```

4. Variações: `--lib shared`, `--type Debug`, `-- -DOPCAO=ON`.

## Se falhar

| Sintoma | Causa provável |
|---|---|
| `undefined reference` | Biblioteca não ligada, ou função C sem `extern "C"` |
| `cannot find -lclang_rt.asan` | Falta `libclang-rt-dev` |
| `No tests were found` | O script exige ao menos um teste; use `--no-test` de forma consciente |
| Erro estranho após trocar compilador | Cache do CMake; use outra pasta com `--out` |

## Pronto quando

O script termina com código 0, os testes rodaram e o sanitizer não relatou nada. Projeto novo: copie [o template](../../templates/cpp-cmake/CMakeLists.txt). Mais em [C++](../../knowledge/linguagens/cpp.md).
