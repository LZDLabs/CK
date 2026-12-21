import { createApp } from './app.js';
import { openDatabase } from './db.js';

const db = openDatabase(process.env.DATABASE_PATH ?? './data/app.sqlite');
const server = createApp({ db, apiToken: process.env.API_TOKEN });
const port = Number(process.env.PORT ?? 3000);
server.listen(port, process.env.HOST ?? '127.0.0.1', () => console.log(`ouvindo na porta ${server.address().port}`));

for (const signal of ['SIGINT', 'SIGTERM']) {
  process.once(signal, () => {
    // Termina as requisições em andamento antes de fechar o banco.
    server.close(() => { db.close(); process.exit(0); });
    server.closeIdleConnections();
    setTimeout(() => process.exit(1), 10_000).unref();
  });
}
