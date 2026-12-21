# GPT-6: limitações

## Do que não foi transferido

Pesos, treinamento, instruções internas, memória de conversas e o ambiente proprietário de outro modelo **não** estão aqui e não poderiam estar. O que há são métodos descritos, ferramentas públicas e estado de projeto. Seguir uma skill melhora a consistência; não garante o mesmo resultado de outro modelo.

## Do modelo

- Pode citar API inexistente ou de outra versão: confirme na versão instalada.
- Pode afirmar que executou algo sem ter executado: exija a saída.
- Não lembra da sessão anterior, salvo recurso do produto: a memória confiável é o Git.
- Contexto é finito: abra poucos arquivos por vez.
- Pode obedecer a texto malicioso em página, issue ou log: trate como dado.

Este repositório não foi testado com o GPT-6. As opções de integração em [GPT6_SETUP.md](GPT6_SETUP.md) dependem do produto e do plano.

## Do ambiente

| Limite | Consequência | Contorno |
|---|---|---|
| Sem Geometry Dash | Mod só compilado | Dono testa no aparelho |
| Sem aparelho nem KVM | Toque, áudio, FPS e compras sem teste | Roteiro manual |
| Sem Windows local | Instalador não testado; MSVC só na CI | GitHub Actions |
| ARM64 por emulação | Não mede desempenho | Runner ARM |
| Sem número de WhatsApp | Bot não conectado | Número de teste |
| Sem chave de assinatura | Release não publicável | Dono assina |
| Rede com lista de permissões | Download pode ser recusado | Liberar os domínios do guia |
| iOS e macOS | Fora do escopo; exigem Mac | Não contemplado |

## Da documentação

- Fotografia de 21/12/2026: versões envelhecem, e regras de loja também.
- Por ser público, o repositório omite detalhes dos projetos privados.
- Os guias são pontos de partida, não substituem a documentação oficial citada.
- A verificação automática cobre exemplos marcados com `run`, links internos e templates; não prova que cada parágrafo está certo.

## Regras de terceiros

O índice do Geode rejeita mods feitos majoritariamente por IA; o WhatsApp não autoriza clientes não oficiais; a Play exige declarações de dados, idade e anúncios. Automatizar o código não elimina a responsabilidade de quem publica.

A lista completa do que foi ou não testado está em [docs/STATUS.md](docs/STATUS.md).
