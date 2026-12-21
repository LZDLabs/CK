#!/usr/bin/env python3
"""Consistência da documentação: links internos, estrutura obrigatória e arquivos vazios."""
from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parent.parent
PROJECT_FILES = ["PROJECT", "ARCHITECTURE", "ENVIRONMENT", "DEPENDENCIES", "BUILD",
                 "TESTING", "KNOWN_ISSUES", "CHANGELOG", "NEXT_STEPS"]
KNOWLEDGE_SECTIONS = ["Conceitos", "Exemplo", "Padrões recomendados", "Erros comuns", "Limitações", "Referências"]
REQUIRED = ["README.md", "AGENTS.md", "AGENT_ONBOARDING.md", "GPT6_SETUP.md", "GPT6_CAPABILITIES.md",
            "GPT6_TOOLCHAIN_GUIDE.md", "GPT6_PROJECT_HANDOFF.md", "GPT6_LIMITATIONS.md", "docs/STATUS.md",
            ".gitignore", ".env.example"]
LINK = re.compile(r"(?<!!)\[[^\]]*\]\(([^)\s]+)\)")
FENCE = re.compile(r"^(```+|~~~+).*?^\1\s*$", re.M | re.S)


def tracked() -> list[Path]:
    out = subprocess.run(["git", "ls-files", "-co", "--exclude-standard", "-z"], cwd=ROOT, capture_output=True, check=True)
    return [ROOT / p for p in out.stdout.decode().split("\0") if p and (ROOT / p).is_file()]


def anchors(text: str) -> set[str]:
    """Âncoras como o GitHub gera: minúsculas, sem pontuação, espaços viram hífen."""
    found = set()
    for title in re.findall(r"^#{1,6}\s+(.+?)\s*$", FENCE.sub("", text), re.M):
        found.add(re.sub(r"[^\w\- ]", "", title.lower()).replace(" ", "-"))
    return found


def main() -> int:
    errors: list[str] = []
    files = tracked()
    markdown = [f for f in files if f.suffix == ".md"]
    for f in files:
        rel = f.relative_to(ROOT)
        if f.stat().st_size == 0:
            errors.append(f"{rel}: arquivo vazio")
        if f.suffix == ".json" and f.name != "tsconfig.json":
            try:
                json.loads(f.read_text("utf-8"))
            except ValueError as e:
                errors.append(f"{rel}: JSON inválido: {e}")
    for f in markdown:
        rel, text = f.relative_to(ROOT), f.read_text("utf-8")
        body = FENCE.sub("", text)
        if len(body.split()) < 25:
            errors.append(f"{rel}: conteúdo curto demais para ser útil")
        if text.count("\n```") % 2 and not text.startswith("```"):
            errors.append(f"{rel}: bloco de código sem fechamento")
        for target in LINK.findall(body):
            if re.match(r"[a-z][a-z0-9+.-]*:", target):
                if target.startswith("http://") and "localhost" not in target:
                    errors.append(f"{rel}: link sem HTTPS: {target}")
                continue
            path, _, anchor = unquote(target).partition("#")
            dest = (f.parent / path).resolve() if path else f
            if not dest.exists():
                errors.append(f"{rel}: link quebrado: {target}")
            elif anchor and dest.suffix == ".md" and anchor not in anchors(dest.read_text("utf-8")):
                errors.append(f"{rel}: âncora inexistente: {target}")

    for name in REQUIRED:
        if not (ROOT / name).is_file():
            errors.append(f"falta {name}")
    for d in sorted(p for p in (ROOT / "projects").iterdir() if p.is_dir()):
        for name in PROJECT_FILES:
            if not (d / f"{name}.md").is_file():
                errors.append(f"{d.relative_to(ROOT)}: falta {name}.md")
    knowledge = [f for f in (ROOT / "knowledge").rglob("*.md") if f.name != "README.md"]
    index = (ROOT / "knowledge/README.md").read_text("utf-8")
    for f in knowledge:
        text = f.read_text("utf-8")
        for section in KNOWLEDGE_SECTIONS:
            if not re.search(rf"^## {section}", text, re.M):
                errors.append(f"{f.relative_to(ROOT)}: falta a seção '{section}'")
        if "https://" not in text.split("## Referências")[-1]:
            errors.append(f"{f.relative_to(ROOT)}: Referências sem link")
        if f.relative_to(ROOT / "knowledge").as_posix() not in index:
            errors.append(f"{f.relative_to(ROOT)}: ausente do índice knowledge/README.md")
    skills_index = (ROOT / "skills/README.md").read_text("utf-8")
    for d in sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir()):
        skill = d / "SKILL.md"
        m = re.match(r"---\nname: ([a-z0-9-]+)\ndescription: (.{40,1024})\n---\n", skill.read_text("utf-8") if skill.is_file() else "")
        if not m or m[1] != d.name:
            errors.append(f"skills/{d.name}: SKILL.md sem frontmatter válido (name = pasta, description de 40+ caracteres)")
        if f"{d.name}/SKILL.md" not in skills_index:
            errors.append(f"skills/{d.name}: ausente do índice skills/README.md")

    for e in errors:
        print("ERRO", e)
    print(f"{len(markdown)} documentos, {len(knowledge)} de conhecimento, {len(errors)} erro(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
