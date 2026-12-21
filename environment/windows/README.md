# Windows

O script de instalação foi escrito em Linux e **não foi executado em um Windows com winget**. A CI compila o template C++ com MSVC; confira o resultado na aba Actions.

## Caminho recomendado

- **WSL2 com Ubuntu 24.04** para quase tudo: `wsl --install -d Ubuntu-24.04` e siga o guia de [Linux](../linux/README.md).
- **Windows nativo** para mods de Windows, MSVC e jogos.

## Instalar no Windows nativo

```powershell
.\scripts\install\windows.ps1 -DryRun            # veja antes
.\scripts\install\windows.ps1 -Android
winget install --id Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

Se o PowerShell recusar o script: `powershell -ExecutionPolicy Bypass -File scripts\install\windows.ps1 -DryRun`.

## Compilar C++

```powershell
cmake -S templates/cpp-cmake -B build
cmake --build build --config Release --parallel
ctest --test-dir build -C Release --output-on-failure
```

Os scripts `.sh` rodam em WSL ou Git Bash. No Git Bash, `doctor.sh` funciona parcialmente.

## Diferenças que causam erro

| Assunto | Windows |
|---|---|
| Tipo de build | Visual Studio escolhe com `--config`, não com `CMAKE_BUILD_TYPE` |
| Biblioteca dinâmica | Nada é exportado por padrão; use `__declspec(dllexport)` ou `GenerateExportHeader` |
| Quebra de linha | `.gitattributes` mantém `.sh` em LF |
| Caminho longo | `git config --global core.longpaths true` |
| Arquivo aberto | Não pode ser apagado nem trocado; o atualizador precisa tratar isso |

## Mod Geode para Windows

Instale o CLI pelas [instruções oficiais](https://docs.geode-sdk.org/getting-started/geode-cli), rode `geode config setup`, `geode sdk install` e `geode build`. Esse caminho **não foi testado** aqui.
