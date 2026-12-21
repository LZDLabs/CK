#!/usr/bin/env bash
# Procura credenciais. Mostra arquivo:linha e o tipo, NUNCA o valor.
# Uso: scripts/check-secrets.sh [--staged | --path PASTA]   (padrão: arquivos versionados + novos)
# Falso positivo legítimo: acrescente "pragma: allowlist secret" na mesma linha.
set -euo pipefail
case ${1:-} in -h|--help) sed -n '2,4p' "${BASH_SOURCE[0]}"; exit 0 ;; esac
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec python3 -I - "$ROOT" "$@" <<'P'
import base64, json, os, re, subprocess, sys
root, args = sys.argv[1], sys.argv[2:]
PATTERNS = {
    "chave privada PEM": r"-----BEGIN (?:[A-Z]+ )*PRIVATE KEY-----",
    "token do GitHub": r"\b(?:gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{40,})",
    "chave AWS": r"\b(?:AKIA|ASIA)[0-9A-Z]{16}\b",
    "chave secreta Supabase": r"\bsb_secret_[A-Za-z0-9_-]{16,}",
    "chave Google API": r"\bAIza[0-9A-Za-z_-]{35}\b",
    "token Hugging Face": r"\bhf_[A-Za-z0-9]{30,}\b",
    "token Slack": r"\bxox[abprs]-[A-Za-z0-9-]{10,}",
    "chave estilo sk-": r"\bsk-[A-Za-z0-9_-]{20,}",
    "webhook do Discord": r"discord(?:app)?\.com/api/webhooks/\d{15,}/[\w-]{20,}",
    "URL com senha": r"\b(?:postgres(?:ql)?|mysql|mongodb(?:\+srv)?|redis)://[^\s:/@]+:(?!senha@|password@|postgres@|\$|<|\.\.\.)[^\s@/]{6,}@",
}
BAD_FILES = re.compile(r"(^|/)(\.env(\.(?!example$)[^/]+)?|[^/]*\.(jks|keystore|p12|pfx)|id_(rsa|ed25519)|creds\.json)$")
JWT = re.compile(r"\beyJ[\w-]{10,}\.(eyJ[\w-]{10,})\.[\w-]{10,}")

def git(*a):
    return subprocess.run(["git", "-C", root, *a], capture_output=True, check=True).stdout.decode().split("\0")

if args[:1] == ["--path"] and len(args) == 2:
    base = args[1]
    files = [os.path.relpath(os.path.join(d, f), base) for d, _, fs in os.walk(base) for f in fs]
    read = lambda f: open(os.path.join(base, f), "rb").read()
elif args == ["--staged"]:
    files = git("diff", "--cached", "--name-only", "--diff-filter=ACMR", "-z")
    read = lambda f: subprocess.run(["git", "-C", root, "show", ":" + f], capture_output=True, check=True).stdout
elif not args:
    files = git("ls-files", "-co", "--exclude-standard", "-z")
    read = lambda f: open(os.path.join(root, f), "rb").read() if os.path.isfile(os.path.join(root, f)) else b""
else:
    sys.exit("uso: check-secrets.sh [--staged | --path PASTA]")

found, scanned = [], 0
for f in filter(None, files):
    if BAD_FILES.search(f):
        found.append((f, 0, "arquivo que não deve ser versionado"))
    try: data = read(f)
    except OSError: continue
    if b"\0" in data[:8192] or len(data) > 5_000_000: continue
    scanned += 1
    for n, line in enumerate(data.decode("utf-8", "replace").splitlines(), 1):
        if "pragma: allowlist secret" in line: continue
        for kind, rx in PATTERNS.items():
            if re.search(rx, line): found.append((f, n, kind))
        for m in JWT.finditer(line):
            p = m.group(1)
            try: role = json.loads(base64.urlsafe_b64decode(p + "=" * (-len(p) % 4))).get("role")
            except Exception: role = None
            # A chave anon do Supabase é pública por projeto; qualquer outro JWT é suspeito.
            if role != "anon": found.append((f, n, f"JWT (role={role})"))
for f, n, kind in found: print(f"{f}:{n}: {kind}")
if found: sys.exit(f"{len(found)} possível(is) credencial(is). Remova, troque a credencial e só então faça commit.")
print(f"nenhuma credencial encontrada em {scanned} arquivos de texto")
P
