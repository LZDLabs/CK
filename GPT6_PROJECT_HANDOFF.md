# GPT-6: passagem dos projetos

Situação conferida em **21/12/2026**. Antes de agir, compare com o remoto.

## Quadro geral

| Projeto | Situação | Verificado nesta passagem | Maior bloqueio |
|---|---|---|---|
| [GeoBR Mod](projects/geobr-mod/PROJECT.md) | Publicado | 1.17.2 compilada para Android64; testes de host | Fonte da 1.17.11 fora do repositório |
| [PulseBreak](projects/pulsebreak/PROJECT.md) | Pronto para teste fechado | 281 testes; AAB com chave descartável | Teste em aparelho e chave do dono |
| [Knockout](projects/knockout/PROJECT.md) | Jogável off-line | APK debug, servidor, conexão ao lobby | Servidor público |
| [Togi Bot](projects/togi-bot/PROJECT.md) | Código completo | Instalação e 173 comandos | Dependências sem versão fixa |
| [LZ Labs](projects/lz-labs/PROJECT.md) | Compila | Lint e build | Conteúdo do catálogo |

## Por onde começar

1. **GeoBR: recuperar a fonte da 1.17.11.** Qualquer outra mudança nessa linha pode desfazer correções já entregues aos jogadores.
2. **PulseBreak: roteiro em aparelho.** O dono testa; você prepara o APK, o roteiro e corrige.
3. **Togi Bot: lockfile e versões fixas.** Pequeno, sem risco e sem depender de ninguém.
4. **Knockout: teste em aparelho** antes de gastar com servidor.
5. **LZ Labs: cadastrar projetos** com textos aprovados.

## Acesso

| Repositório | Visibilidade | Branch de trabalho |
|---|---|---|
| `LZDLabs/GeoBrGDPS` | Privado | `main` (GD 2.2081), `gd2209-natal` (GD 2.2091) |
| `LZDLabs/PulseBreak-cod-Fonte` | Privado | `pulsebreak-1.0.1` |
| `LZDLabs/Knockout-` | Privado | `claude/loving-hamilton-ybe5vt` |
| `LZDLabs/Archives` (Togi Bot) | Público | padrão |
| `LZDLabs/LZD-Labs` | Público | padrão |

O dono autoriza os privados no GitHub. Chaves de assinatura, conta da Play, Supabase e número do WhatsApp continuam com ele.

## O que só o dono resolve

- Localizar a fonte da 1.17.11.
- Instalar e testar em aparelho.
- Fornecer chave de assinatura ou assinar localmente.
- Autorizar migração, publicação e gastos.
- Escolher licença, nome da marca e visibilidade dos repositórios.

## Cuidados ao retomar

- Os documentos internos do PulseBreak e do GeoBR têm trechos de versões antigas.
- Nada foi alterado nos repositórios dos projetos nem nos backends durante esta passagem.
- Informação privada encontrada no trabalho fica no repositório privado, não neste.

Método: skill [continuar-projeto](skills/continuar-projeto/SKILL.md).
