# Problemas conhecidos do Knockout

Situação em 21/12/2026.

1. **Não há servidor público.** O app oferece só partida off-line, sem recompensa.
2. **Desempenho no celular não foi medido.** Os ganhos relatados vêm de desktop com renderização por software.
3. **AAB não configurado** e `targetSdk` 34 no APK de debug.
4. **Release depende da chave do dono.**
5. **Erros na primeira importação**: fonte ainda não importada e `Parameter "t" is null`. Importe duas vezes e avalie a segunda.
6. **README diz 12 mapas; o código e `docs/estado.md` têm 16.**
7. **Sem distribuição entre servidores**: o app usa o primeiro da lista que aceita o modo.
8. **Painel web sem hospedagem** e painel interno não testado em celular.
9. **Trabalho todo em uma branch de nome automático.** Falta definir a principal.
10. Compras e anúncios premiados não existem; a caixa de anúncio aparece como "em breve".
