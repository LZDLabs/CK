# Python

Usado nas ferramentas de build, geração de arte e testes do GeoBR e do Knockout, e no backend do NOMA (FastAPI).

## Conceitos

- **Tudo é objeto e nomes são referências.** `b = a` não copia. Argumento padrão mutável é criado uma vez só, na definição.
- **Iteradores e geradores** processam um item por vez: arquivos grandes sem estourar a memória.
- **Context managers** (`with`) são o RAII do Python.
- **GIL**: threads ajudam em I/O. Para CPU use `ProcessPoolExecutor`, NumPy ou extensão nativa. A build *free-threaded* existe desde a 3.13, mas não é a padrão.
- **Anotações de tipo não são verificadas em execução**; use mypy ou pyright, e valide dado externo (Pydantic ou à mão).

## Exemplo

Gravação atômica, que nunca deixa um JSON pela metade se o processo cair:

```python run
from __future__ import annotations

import json
import os
import tempfile
from collections.abc import Iterator
from contextlib import contextmanager
from dataclasses import asdict, dataclass, field
from pathlib import Path


@contextmanager
def atomic_write(path: Path) -> Iterator[object]:
    # O temporário fica na MESMA pasta: os.replace só é atômico no mesmo sistema de arquivos.
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=f".{path.name}.")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            yield f
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, path)
    except BaseException:
        os.unlink(tmp)
        raise


@dataclass(frozen=True, slots=True)
class Save:
    level: int
    items: tuple[str, ...] = field(default=())

    @classmethod
    def load(cls, path: Path) -> Save:
        data = json.loads(path.read_text(encoding="utf-8"))
        if not isinstance(data.get("level"), int) or data["level"] < 1:
            raise ValueError("level inválido")
        return cls(level=data["level"], items=tuple(map(str, data.get("items", ()))))


with tempfile.TemporaryDirectory() as d:
    path = Path(d) / "save.json"
    with atomic_write(path) as f:
        json.dump(asdict(Save(3, ("chapéu",))), f, ensure_ascii=False)
    assert Save.load(path) == Save(3, ("chapéu",))

    try:
        with atomic_write(path) as f:
            f.write("{ metade")
            raise RuntimeError("queda de energia simulada")
    except RuntimeError:
        pass
    assert Save.load(path).level == 3, "o arquivo antigo tem de sobreviver"
    assert os.listdir(d) == ["save.json"], "não pode sobrar temporário"
```

## Padrões recomendados

- Um ambiente por projeto: `python3 -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt`.
- `pathlib` para caminhos, `encoding="utf-8"` sempre explícito, `datetime.now(timezone.utc)`.
- `subprocess.run([...], check=True)` com lista. Nunca `shell=True` com dado externo.
- SQL com parâmetros (`cursor.execute("… WHERE id = ?", (id,))`).
- `python3 -I` ao rodar um script perto de arquivos não confiáveis: ignora módulos plantados na pasta atual.
- `except` específico, e `raise … from exc` para manter a causa.

## Erros comuns

- `def f(items=[])`: a lista é compartilhada entre chamadas. Use `None` e crie dentro.
- `except:` nu engole `KeyboardInterrupt`.
- `is` para comparar valor; só serve para `None`, `True`, `False` e identidade.
- Alterar lista ou dicionário durante a iteração.
- `pickle.loads` de dado externo executa código arbitrário. Use JSON.
- `pip install` no Python do sistema: o Ubuntu 24.04 e o Debian recusam (PEP 668). Use venv.

## Limitações

Lento em laços puros de CPU, consome mais memória que linguagens compiladas, e distribuir como executável único exige ferramentas externas (PyInstaller, Nuitka).

## Referências

- [Documentação oficial](https://docs.python.org/3/) · [venv](https://docs.python.org/3/library/venv.html) · [asyncio](https://docs.python.org/3/library/asyncio.html)
- [Guia de empacotamento](https://packaging.python.org/) · [PEP 8](https://peps.python.org/pep-0008/)
