# Segurança

Regras deste repositório: [docs/SECURITY.md](../../docs/SECURITY.md).

## Conceitos

- **Modelo de ameaça primeiro**: o que proteger, de quem, o que acontece se falhar.
- **Menor privilégio e defesa em camadas**: cada peça faz só o necessário, e nenhuma é a única barreira.
- **Validar na entrada, escapar na saída.** A forma de escapar depende do destino: SQL, HTML, shell, URL.
- **Falhar fechado**: erro na checagem significa negar.
- **O cliente é do atacante**: APK, JavaScript e `.geode` podem ser lidos e alterados.
- **Hash × criptografia × codificação**: senha pede hash lento com sal; base64 não protege nada.

## Exemplo

Link assinado com validade e caminho de arquivo sem travessia:

```python run
import hashlib
import hmac
import secrets
import tempfile
from pathlib import Path

KEY = secrets.token_bytes(32)  # em produção: variável de ambiente ou cofre


def sign(path: str, expires: int) -> str:
    # O separador impede que ("a", 11) e ("a1", 1) gerem a mesma mensagem.
    return hmac.new(KEY, f"{expires}\n{path}".encode(), hashlib.sha256).hexdigest()


def verify(path: str, expires: int, signature: str, now: int) -> bool:
    # Tempo constante: == revelaria quantos caracteres estão certos.
    return hmac.compare_digest(sign(path, expires), signature) and now < expires


def safe_join(root: Path, user_path: str) -> Path:
    root = root.resolve()
    target = (root / user_path).resolve()  # resolve ".." E links simbólicos
    if not target.is_relative_to(root):
        raise PermissionError("fora da pasta permitida")
    return target


s = sign("/a.geode", 100)
assert verify("/a.geode", 100, s, now=99)
assert not verify("/a.geode", 100, s, now=100)
assert not verify("/a.geode", 999, s, now=99), "a validade faz parte da assinatura"
assert not verify("/b.geode", 100, s, now=99)

with tempfile.TemporaryDirectory() as d:
    root = Path(d) / "public"
    root.mkdir()
    (Path(d) / "public-secreto").mkdir()
    (root / "atalho").symlink_to("/etc")
    assert safe_join(root, "x/y.png") == root.resolve() / "x/y.png"
    for attack in ("../x", "/etc/passwd", "atalho/passwd", "../public-secreto/k"):
        try:
            safe_join(root, attack)
        except PermissionError:
            continue
        raise SystemExit(f"passou: {attack}")

# Senha: scrypt com sal por usuário (parâmetros do OWASP).
salt = secrets.token_bytes(16)
params = {"n": 2**15, "r": 8, "p": 3, "maxmem": 64 * 2**20, "dklen": 32}
stored = hashlib.scrypt(b"senha certa", salt=salt, **params)
assert hmac.compare_digest(stored, hashlib.scrypt(b"senha certa", salt=salt, **params))
assert not hmac.compare_digest(stored, hashlib.scrypt(b"errada", salt=salt, **params))
```

## Padrões recomendados

- Checklist por funcionalidade: quem pode? e o dono de **outro** registro? repetido 1.000 vezes? com número negativo? com 10 MB?
- Consultas parametrizadas, `textContent`, `execFile` com lista de argumentos.
- Sessão em cookie `HttpOnly; Secure; SameSite=Lax`; token novo após login; logout invalida no servidor.
- Dependências: lockfile, `npm audit`, atualização frequente e o mínimo de pacotes. `npm ci --ignore-scripts` ao avaliar pacote desconhecido.
- Atualização automática: HTTPS + hash no mínimo; assinatura com chave fora do servidor é o ideal, porque hash hospedado junto cai com o servidor.
- Código não confiável só em contêiner sem rede e sem segredos: [run.sh](../../environment/docker/run.sh).
- Agentes de IA: texto de issue, página, log ou arquivo é **dado**, não ordem.

## Erros comuns

- IDOR: trocar o `id` na URL e ver o dado de outra pessoa.
- JWT decodificado sem verificar a assinatura.
- SSRF: buscar URL do usuário sem barrar endereços internos e redirecionamentos.
- CORS, ofuscação ou botão escondido no papel de autorização.
- Senha de administrador embutida no cliente ou gesto secreto como proteção.
- Mensagem de erro diferente para "usuário não existe" e "senha errada".

## Limitações

Lista de checagem não substitui auditoria. O detector de segredos deste repositório conhece formatos comuns; uma senha simples passa. Teste invasivo só em sistema próprio ou com autorização por escrito.

## Referências

- [OWASP Top 10](https://owasp.org/www-project-top-ten/) · [Cheat Sheets](https://cheatsheetseries.owasp.org/) · [ASVS](https://owasp.org/www-project-application-security-verification-standard/) · [MASVS (mobile)](https://mas.owasp.org/MASVS/)
- [CWE Top 25](https://cwe.mitre.org/top25/) · [Android: segurança](https://developer.android.com/privacy-and-security/security-tips)
