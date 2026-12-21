# Sistemas operacionais

## Conceitos

- **Processo × thread**: processo tem memória isolada; threads a compartilham. `fork` duplica, `exec` substitui.
- **Memória virtual**: páginas mapeadas sob demanda. RSS é o que está em RAM; VSZ é só reserva. Páginas podem ter 4 KB ou 16 KB: o Android 15+ tem aparelhos de 16 KB, e bibliotecas nativas precisam desse alinhamento.
- **Descritores de arquivo** cobrem arquivo, socket e pipe, e têm limite por processo (`ulimit -n`).
- **Sinais**: SIGTERM pede, SIGKILL obriga. Em contêiner, o PID 1 não tem ação padrão para SIGTERM.
- **Sistemas de arquivos**: `write` vai para o cache; só `fsync` persiste. `rename` no mesmo sistema é atômico.
- **Isolamento**: namespaces (o que o processo vê) + cgroups (quanto usa) + seccomp e capabilities (o que pode chamar) = contêiner.

## Exemplo

Processo que termina de forma limpa ao receber SIGTERM, como em `docker stop` ou deploy:

```python run
import os
import signal
import subprocess
import sys
import textwrap

worker = textwrap.dedent("""
    import signal, sys, threading
    stop = threading.Event()
    # No tratador, só sinalize: ele interrompe o código em qualquer ponto.
    signal.signal(signal.SIGTERM, lambda *_: stop.set())
    print("pronto", flush=True)
    done = 0
    while not stop.wait(0.01):
        done += 1            # termina o item atual antes de olhar o sinal
    print("fechou", flush=True)
    sys.exit(0 if done >= 0 else 1)
""")
p = subprocess.Popen([sys.executable, "-I", "-c", worker], stdout=subprocess.PIPE, text=True)
assert p.stdout is not None
assert p.stdout.readline() == "pronto\n"
p.send_signal(signal.SIGTERM)
out, _ = p.communicate(timeout=5)
assert (out, p.returncode) == ("fechou\n", 0)

# Morte por sinal aparece como -N aqui e como 128+N no shell (137 = SIGKILL, comum em falta de memória).
p = subprocess.Popen(["sleep", "30"])
p.kill()
assert p.wait() == -signal.SIGKILL
assert subprocess.run(["bash", "-c", "kill -9 $$"]).returncode == -9
assert os.sysconf("SC_PAGE_SIZE") in (4096, 16384, 65536)
```

Diagnóstico rápido no Linux:

```bash
ps aux --sort=-rss | head        # quem usa memória
ss -ltnp                         # quem escuta em qual porta
lsof -p PID | wc -l              # descritores abertos
strace -f -e trace=file CMD      # que arquivos ele procura
dmesg | grep -i 'killed process' # foi o OOM killer?
df -h; df -i                     # espaço E inodes
```

## Padrões recomendados

- Trate SIGTERM: pare de aceitar, termine o que está em andamento, feche o banco, saia em menos de 10 s.
- Em contêiner use `CMD ["programa"]` (forma exec) e `--init`, para sinais e processos zumbis.
- Rode sem root, com sistema de arquivos somente leitura quando possível.
- Serviço em Linux: unidade systemd com `Restart=on-failure` e `NoNewPrivileges=yes`.

## Erros comuns

- `npm start` como PID 1 pode não repassar sinais; chame `node` direto.
- Arquivo de trava com PID velho impede reiniciar; `flock` some junto com o processo.
- Caminho sensível a maiúsculas funciona no Windows e no macOS e quebra no Linux.
- `/tmp` previsível permite ataque por link simbólico; use `mktemp`.
- Diferenciar "disco cheio" de "arquivo apagado ainda aberto": o espaço só volta quando o processo fecha.

## Limitações

Contêiner compartilha o kernel e não é fronteira forte contra código hostil; para isso use VM ou microVM. `strace` e `gdb` costumam exigir permissão de ptrace em ambientes restritos.

## Referências

- [Linux man-pages](https://man7.org/linux/man-pages/) · [Documentação do kernel](https://docs.kernel.org/)
- [Páginas de 16 KB no Android](https://developer.android.com/guide/practices/page-sizes) · [Operating Systems: Three Easy Pieces](https://pages.cs.wisc.edu/~remzi/OSTEP/)
- [Windows: processos e threads](https://learn.microsoft.com/windows/win32/procthread/processes-and-threads)
