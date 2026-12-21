# Ambiente do portal LZ Labs

- Node.js 22 e npm.
- Nenhuma variável de ambiente, chave ou serviço externo.

```bash
git clone https://github.com/LZDLabs/LZD-Labs.git && cd LZD-Labs
npm ci && npm run dev      # http://localhost:3000
```

## Aviso para agentes

O `AGENTS.md` do projeto pede para ler a documentação que vem instalada em `node_modules/next/dist/docs/` antes de escrever código. Faça isso: esta versão do Next.js tem mudanças em relação ao que modelos costumam ter aprendido, e a documentação local corresponde exatamente à versão usada.

Rodar `next dev` pode reescrever blocos do `AGENTS.md`. É esperado.
