# Engenharia reversa responsável

## Conceitos

- **Para quê**: interoperar, investigar crash sem código-fonte, auditar o próprio app, analisar malware em laboratório, criar mods permitidos.
- **Limites**: leis de direito autoral, contratos (EULA) e regras das lojas variam por país. Em dúvida, procure orientação jurídica. Não use para piratear, burlar pagamento, trapacear em partidas on-line ou atacar terceiros.
- **Estática** (ler sem executar) × **dinâmica** (observar executando). Comece pela estática.
- **Formatos**: ELF (Linux, Android), PE (Windows), DEX (Android), ZIP (APK, AAB, `.geode`).
- **ABI**: registradores de argumentos, layout de objetos e vtables. É o que permite que um *hook* funcione.

## Exemplo

Auditar o próprio binário: quais bibliotecas ele exige? É a mesma ideia do `tests/elf_needed.py` do GeoBR, criado depois que uma dependência indevida impediu o mod de carregar.

```python run
import struct
import sys


def elf64_needed(data: bytes) -> list[str]:
    """Bibliotecas dinâmicas (DT_NEEDED) de um ELF de 64 bits little-endian."""
    if data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
        raise ValueError("não é ELF64 little-endian")
    phoff, = struct.unpack_from("<Q", data, 32)
    phentsize, phnum = struct.unpack_from("<HH", data, 54)
    loads, dynamic = [], None
    for i in range(phnum):
        kind, _, offset, vaddr, _, filesz, _, _ = struct.unpack_from("<IIQQQQQQ", data, phoff + i * phentsize)
        if kind == 1:
            loads.append((vaddr, offset, filesz))
        elif kind == 2:
            dynamic = (offset, filesz)
    if dynamic is None:
        return []  # estático

    def to_offset(address: int) -> int:
        for vaddr, offset, size in loads:
            if vaddr <= address < vaddr + size:
                return address - vaddr + offset
        raise ValueError("endereço fora dos segmentos")

    names, strtab = [], None
    for pos in range(dynamic[0], sum(dynamic), 16):
        tag, value = struct.unpack_from("<qQ", data, pos)
        if tag == 0:
            break
        if tag == 1:
            names.append(value)
        elif tag == 5:
            strtab = to_offset(value)
    if names and strtab is None:
        raise ValueError("sem tabela de strings")
    return [data[strtab + n:data.index(b"\0", strtab + n)].decode() for n in names]


try:
    elf64_needed(b"MZ" + bytes(100))
    raise SystemExit("aceitou um PE")
except ValueError:
    pass
if sys.platform == "linux":
    with open("/bin/ls", "rb") as f:
        libs = elf64_needed(f.read())
    assert any(lib.startswith(("libc.", "ld-musl")) for lib in libs), libs
```

Ferramentas do dia a dia:

```bash
file x; strings -n 8 x | head; sha256sum x          # identificação
readelf -Wd lib.so; nm -DC --defined-only lib.so    # dependências e símbolos exportados
objdump -dC --no-show-raw-insn lib.so | less        # assembly
"$ANDROID_HOME"/build-tools/36.0.0/aapt2 dump badging app.apk
unzip -l mod.geode
```

Descompiladores: Ghidra (nativo) e jadx (DEX). Instrumentação: Frida, **só** em app próprio ou autorizado.

## Padrões recomendados

- Trabalhe em cópia, em VM ou contêiner sem rede; registre o hash da amostra.
- Anote cada descoberta com versão, plataforma e grau de certeza.
- Reaproveite bindings públicos (Geode) em vez de procurar endereços de novo.
- Audite o que **você** publica: segredos em `strings`, símbolos, dependências, permissões.
- Achou vulnerabilidade de terceiro? Divulgação responsável, com prazo e sem dados de usuários.

## Erros comuns

- Executar amostra desconhecida na máquina de trabalho.
- Confiar no pseudocódigo do descompilador como se fosse o original.
- Fixar endereço de uma versão e usar em outra.
- Extrair ZIP não confiável sem checar `../` (*zip slip*).

## Limitações

Otimização, *inlining* e ofuscação apagam estrutura. O leitor acima cobre só ELF64 little-endian com cabeçalhos de programa válidos.

## Referências

- [Ghidra](https://github.com/NationalSecurityAgency/ghidra) · [jadx](https://github.com/skylot/jadx) · [elf(5)](https://man7.org/linux/man-pages/man5/elf.5.html) · [ABI ARM64](https://github.com/ARM-software/abi-aa)
- [Formato DEX](https://source.android.com/docs/core/runtime/dex-format) · [OWASP MASTG](https://mas.owasp.org/MASTG/) · [Divulgação responsável](https://cheatsheetseries.owasp.org/cheatsheets/Vulnerability_Disclosure_Cheat_Sheet.html)
