# Próximos passos do GeoBR Mod

1. **Recuperar a fonte da 1.17.11** e enviá-la ao remoto com tag. Bloqueia todo o resto na linha 2.2091. Depende do dono.
2. Marcar com tag o commit de cada versão publicada daqui em diante.
3. Investigar `progression_layout.py`: corrigir a verificação ou a tela.
4. Levar `EXTERNALS` ao `CMakeLists.txt`, para compilar sem o jogo, e criar uma CI que compile Android64 a cada push.
5. Decidir o destino de cada branch: qual é a linha principal, o que juntar e o que arquivar.
6. Substituir o README antigo por um que descreva a versão atual.
7. Rodar o roteiro em aparelho e registrar modelo, versão e resultado.

**Pronto quando** (itens 1 a 4): um clone limpo compila a versão publicada e a CI guarda o pacote com o hash.
