import { app } from './app.js';
import { env } from './config/env.js';
import { pool, testConnection } from './db/index.js';

async function bootstrap() {
  try {
    await testConnection();
    console.log(`[DB] Terhubung ke MySQL ${env.db.host}:${env.db.port}/${env.db.name}`);

    const server = app.listen(env.port, () => {
      console.log(`[SERVER] REST API berjalan di http://localhost:${env.port}`);
      console.log(`[SERVER] CORS diizinkan untuk: ${env.corsOrigin}`);
    });

    // Menutup koneksi dengan rapi ketika proses dihentikan (Ctrl + C).
    const shutdown = async (signal: string) => {
      console.log(`\n[SERVER] Menerima ${signal}, menutup server...`);
      server.close(async () => {
        await pool.end();
        console.log('[SERVER] Server dan koneksi database ditutup');
        process.exit(0);
      });
    };

    process.on('SIGINT', () => void shutdown('SIGINT'));
    process.on('SIGTERM', () => void shutdown('SIGTERM'));
  } catch (error) {
    console.error('[FATAL] Gagal menjalankan server:', error);
    process.exit(1);
  }
}

void bootstrap();
