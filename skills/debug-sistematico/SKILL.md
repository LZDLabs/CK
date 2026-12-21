---
name: debug-sistematico
description: Investiga erros, crashes e comportamentos inesperados por reprodução, redução e hipóteses testáveis. Use sempre que algo falha e a causa não é evidente.
---

# Debug sistemático

1. **Colete**: mensagem completa, versão, hash do binário, aparelho, o que mudou. Leia o **primeiro** erro do log.
2. **Reproduza** com um comando. Não reproduz? Acrescente registro e diga que a causa é hipótese.
3. **Reduza**: tire metade da entrada, dos mods ou da configuração. Regressão: `git bisect run`.
4. **Formule**: "acho que X, porque Y; se for verdade, Z acontece". Teste Z com a menor mudança possível.
5. **Corrija na origem** do valor ruim, não onde explodiu.
6. **Trave**: teste que falha sem a correção e passa com ela. Confirme os dois lados.
7. **Procure irmãos**: o mesmo erro em outros lugares do código.
8. **Registre** no `KNOWN_ISSUES.md` ou no `CHANGELOG.md` do projeto.

Três hipóteses erradas seguidas: pare, releia os fatos e questione o que você supôs desde o início, como a versão em execução.

## Atalhos

| Sintoma | Primeira ferramenta |
|---|---|
| Crash nativo | ASan; no Android, `adb logcat -b crash` + `ndk-stack` |
| Trava | `gdb -p PID -batch -ex 'thread apply all bt'` |
| Só às vezes | ThreadSanitizer, repetir 100 vezes |
| Só em produção | comparar versão, configuração, dados e permissão |
| 403 ou 401 | RLS, `grant`, token vencido, relógio |

## Pronto quando

Você explica a causa em duas frases e o teste prova. Teoria e ferramentas em [Debugging](../../knowledge/qualidade/debugging.md).
