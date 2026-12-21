# x86_64

Arquitetura de referência: todos os testes registrados em [STATUS](../../docs/STATUS.md) rodaram nela, em Ubuntu 24.04. É também a única em que o Google publica NDK e build-tools para Linux, portanto o caminho direto para Android e Geode.

## Nível de instruções

| Opção | Alcance |
|---|---|
| (padrão) `x86-64` | Qualquer processador de 64 bits. **Use em tudo que será distribuído** |
| `-march=x86-64-v2` | Aproximadamente 2009 em diante (SSE4.2) |
| `-march=x86-64-v3` | Aproximadamente 2013 em diante (AVX2); alguns modelos baratos não têm |
| `-march=native` | Só a máquina que compilou |

Entregar um binário feito com `native` causa `Illegal instruction` em outra máquina.

```bash
build-system/cpp.sh PROJETO -- -DCMAKE_CXX_FLAGS=-march=x86-64-v2
readelf -h BINARIO | grep Machine
ld.so --help | grep supported     # níveis aceitos por esta máquina (glibc)
```

## Compatibilidade de glibc

Um binário ligado no Ubuntu 24.04 pode falhar em sistema mais antigo com ``version `GLIBC_2.38' not found``. Opções: compilar na distribuição mais antiga que você suporta, em contêiner, ou gerar estático em [Alpine](../alpine/README.md). Veja o que o binário exige:

```bash
objdump -T BINARIO | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -1
```

Virtualização para o emulador Android aparece como `/dev/kvm`. Referência: [níveis da psABI](https://gitlab.com/x86-psABIs/x86-64-ABI).
