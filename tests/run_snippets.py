#!/usr/bin/env python3
"""Compila e executa os exemplos da documentação marcados com ` ```LINGUAGEM run `.

Um exemplo passa quando termina com código 0: ele deve conferir o próprio resultado.
Linguagem sem ferramenta instalada é PULADA e contada, nunca dada como aprovada.
Uso: tests/run_snippets.py [--require-all] [ARQUIVO.md ...]
"""
from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BLOCK = re.compile(r"^```(\w+) run\n(.*?)^```\s*$", re.M | re.S)
CSPROJ = """<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><OutputType>Exe</OutputType>
<TargetFramework>{tfm}</TargetFramework><Nullable>enable</Nullable><ImplicitUsings>enable</ImplicitUsings>
<TreatWarningsAsErrors>true</TreatWarningsAsErrors></PropertyGroup></Project>"""
WARN = ["-Wall", "-Wextra", "-Werror", "-fsanitize=address,undefined", "-fno-sanitize-recover=all", "-pthread"]

# linguagem: (ferramenta exigida, arquivo, comandos)
RUNNERS = {
    "c": ("gcc", "a.c", [["gcc", "-std=c17", *WARN, "a.c", "-o", "a"], ["./a"]]),
    "cpp": ("g++", "a.cpp", [["g++", "-std=c++20", *WARN, "a.cpp", "-o", "a"], ["./a"]]),
    "python": ("python3", "a.py", [["python3", "-I", "-W", "error", "a.py"]]),
    "js": ("node", "a.mjs", [["node", "a.mjs"]]),
    "ts": ("node", "a.mts", [["node", "--experimental-strip-types", "--no-warnings", "a.mts"]]),
    "bash": ("bash", "a.sh", [["bash", "a.sh"]]),
    "java": ("java", "Main.java", [["java", "-ea", "Main.java"]]),
    "kotlin": ("kotlinc", "a.kt", [["kotlinc", "a.kt", "-include-runtime", "-d", "a.jar"], ["java", "-ea", "-jar", "a.jar"]]),
    "rust": ("rustc", "a.rs", [["rustc", "--edition", "2021", "-D", "warnings", "a.rs"], ["./a"]]),
    "csharp": ("dotnet", "Program.cs", [["dotnet", "run", "--project", "a.csproj"]]),
    "sql": ("python3", "a.sql", [["python3", "-I", "-c",
            "import sqlite3; sqlite3.connect(':memory:').executescript(open('a.sql', encoding='utf-8').read())"]]),
}


def run(job: tuple[Path, int, str, str]) -> tuple[str, str, str]:
    path, line, lang, code = job
    where = f"{path.relative_to(ROOT)}:{line} ({lang})"
    if lang not in RUNNERS:
        return "fail", where, "linguagem sem executor"
    tool, name, commands = RUNNERS[lang]
    if not shutil.which(tool):
        return "skip", where, f"{tool} não instalado"
    with tempfile.TemporaryDirectory(prefix="lz-snippet-") as tmp:
        Path(tmp, name).write_text(code, "utf-8")
        if lang == "csharp":
            major = subprocess.run(["dotnet", "--version"], capture_output=True, text=True).stdout.split(".")[0]
            Path(tmp, "a.csproj").write_text(CSPROJ.format(tfm=f"net{major}.0"))
        for command in commands:
            try:
                r = subprocess.run(command, cwd=tmp, capture_output=True, text=True, timeout=120)
            except subprocess.TimeoutExpired:
                return "fail", where, "tempo esgotado"
            if r.returncode:
                return "fail", where, (r.stdout + r.stderr)[-1500:]
    return "ok", where, ""


def main() -> int:
    args = sys.argv[1:]
    strict = "--require-all" in args
    files = [Path(a).resolve() for a in args if not a.startswith("--")] or sorted(
        p for d in ("knowledge", "skills", "docs", "workflows") for p in (ROOT / d).rglob("*.md"))
    jobs = []
    for f in files:
        text = f.read_text("utf-8")
        for m in BLOCK.finditer(text):
            jobs.append((f, text[:m.start()].count("\n") + 1, m[1], m[2]))
    with ThreadPoolExecutor(4) as pool:
        results = list(pool.map(run, jobs))
    for status, where, detail in results:
        if status != "ok":
            print(f"{'PULADO' if status == 'skip' else 'FALHA '} {where}: {detail}")
    count = {s: sum(r[0] == s for r in results) for s in ("ok", "skip", "fail")}
    print(f"exemplos: {count['ok']} executados com sucesso, {count['skip']} pulados, {count['fail']} com falha")
    return 1 if count["fail"] or (strict and count["skip"]) or not jobs else 0


if __name__ == "__main__":
    sys.exit(main())
