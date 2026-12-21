# Togi Bot

Bot modular de WhatsApp para grupos: moderação, economia, animais virtuais, RPG, jogos, figurinhas, mídia e IA.

| Item | Valor |
|---|---|
| Pacote | `togi-bot` 1.0.0 |
| Stack | Node.js 24 ou superior, módulos ES, Baileys, SQLite |
| Código | [LZDLabs/Archives](https://github.com/LZDLabs/Archives), público |
| Licença | **Proprietária**: ler é possível, copiar para outro projeto não |
| Hospedagem prevista | Contêiner na Northflank, com volume |

## Funcionalidades presentes no código

- 173 comandos, com 414 nomes ou apelidos, carregados automaticamente das pastas.
- Economia com moeda própria (Token), loja, inventário, missões, batalha e ranking.
- Figurinhas, áudio com efeitos, busca de música e separação vocal opcional.
- Conversa por IA com Mistral.
- Persistência local em SQLite e cópia opcional no Supabase.

## Antes de mexer

O Baileys não é oficial: o número pode ser bloqueado. Leia [bots de WhatsApp](../../knowledge/aplicacoes/bots-whatsapp.md). A pasta de sessão equivale à senha da conta e nunca entra no Git.
