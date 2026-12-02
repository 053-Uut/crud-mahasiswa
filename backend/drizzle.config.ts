import { defineConfig } from 'drizzle-kit';
import 'dotenv/config';

/**
 * Konfigurasi Drizzle Kit untuk membuat dan menjalankan migrasi.
 * File migrasi akan tersimpan di folder `drizzle`.
 */
const host = process.env.DB_HOST ?? 'localhost';
const port = process.env.DB_PORT ?? '3306';
const user = process.env.DB_USER ?? 'root';
const password = process.env.DB_PASSWORD ?? '';
const database = process.env.DB_NAME ?? 'crud_mahasiswa';

/**
 * Drizzle Kit menolak password kosong jika memakai objek kredensial,
 * sehingga kita memakai URL koneksi. Password kosong tetap didukung.
 */
const credentials = password
  ? `${encodeURIComponent(user)}:${encodeURIComponent(password)}@${host}:${port}/${database}`
  : `${encodeURIComponent(user)}@${host}:${port}/${database}`;

export default defineConfig({
  schema: './src/db/schema.ts',
  out: './drizzle',
  dialect: 'mysql',
  dbCredentials: {
    url: `mysql://${credentials}`,
  },
  verbose: true,
  strict: false,
});
