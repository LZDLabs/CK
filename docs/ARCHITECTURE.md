# Arquitetura do repositório

```text
versions.env ──► instaladores ──► máquina, Docker, CI
      │                               │
      └──► doctor ◄───────────────────┘
templates ──► build-system ──► verify-artifact ──► artefato + SHA-256
knowledge ◄── skills ◄── workflows ◄── agents
projects  (estado; o código fica em outros repositórios)
validate.sh ──► tudo acima, igual na máquina e na CI
```

## Decisões

| Decisão | Motivo | Custo aceito |
|---|---|---|
| Uma fonte de versões | Evita instalador, imagem e CI diferentes | Arquivo precisa ser lido por todos |
| Bash e Python padrão, sem dependências | Funciona em máquina recém-criada | Bash é verboso para lógica complexa |
| Verificar o artefato, não só o código de saída | Ferramentas saem com 0 mesmo falhando | Um passo a mais |
| Exemplos executáveis | Documentação não envelhece em silêncio | Exemplos precisam ser curtos |
| SDK baixado, com hash, e não versionado | Tamanho e licença | Exige rede na instalação |
| Projetos descritos, não copiados | Três são privados; uma cópia divergiria | É preciso ter acesso para trabalhar |
| Conhecimento (o quê) separado de skill (como) | O agente abre pouca coisa por tarefa | Mais arquivos |
| Etiquetas de situação | Diferencia fato de intenção | Precisa de manutenção |

## Acrescentar algo

- **Ferramenta:** `versions.env`, instalador, doctor, tabela de toolchains.
- **Template:** pasta, passo em `validate.sh`, linha no índice.
- **Guia ou skill:** siga o final do índice correspondente.
- **Projeto:** nove documentos; `tests/check_docs.py` cobra.
