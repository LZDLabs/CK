# Executar o Togi Bot

Não há etapa de compilação.

```bash
git clone https://github.com/LZDLabs/Archives.git togi && cd togi
cp .env.example .env     # preencha com um número de TESTE
npm install
npm start                # ou: npm run dev
```

Na primeira vez, o bot mostra um código de pareamento: WhatsApp > Aparelhos conectados > Conectar com número de telefone.

## Contêiner

```bash
docker build -t togi .
docker run --rm --env-file .env -v togi-data:/app/data togi
```

## Resultado em 21/12/2026

`npm install` funcionou em **Node 22**, abaixo do que o projeto declara. O adaptador SQLite respondeu e o carregador encontrou 173 comandos. A imagem Docker não foi construída, e o bot **não foi conectado** ao WhatsApp.

## Implantar

Pare a instância antiga antes de iniciar a nova; as duas não podem usar a sessão ao mesmo tempo. Faça cópia do volume antes de atualizar.
