import 'dotenv/config';

/**
 * Membaca dan memvalidasi konfigurasi environment.
 * Semua nilai dibaca dari file .env agar tidak hard-code di dalam kode.
 */
function required(name: string, fallback?: string): string {
  const value = process.env[name] ?? fallback;
  if (value === undefined || value === '') {
    throw new Error(`Environment variable ${name} wajib diisi. Periksa file .env`);
  }
  return value;
}

export const env = {
  port: Number(process.env.PORT ?? 3000),
  nodeEnv: process.env.NODE_ENV ?? 'development',
  db: {
    host: required('DB_HOST', 'localhost'),
    port: Number(process.env.DB_PORT ?? 3306),
    user: required('DB_USER', 'root'),
    password: process.env.DB_PASSWORD ?? '',
    name: required('DB_NAME', 'crud_mahasiswa'),
  },
  corsOrigin: process.env.CORS_ORIGIN ?? 'http://localhost:5000',
};
