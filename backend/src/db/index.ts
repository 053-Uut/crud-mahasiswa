import { drizzle } from 'drizzle-orm/mysql2';
import mysql from 'mysql2/promise';
import { env } from '../config/env.js';
import * as schema from './schema.js';

/**
 * Pool koneksi MySQL.
 * Menggunakan pool agar koneksi dapat dipakai ulang dan lebih efisien.
 */
export const pool = mysql.createPool({
  host: env.db.host,
  port: env.db.port,
  user: env.db.user,
  password: env.db.password,
  database: env.db.name,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  dateStrings: true,
});

export const db = drizzle(pool, { schema, mode: 'default' });

/** Memastikan database benar-benar bisa dihubungi saat server dinyalakan. */
export async function testConnection(): Promise<void> {
  const connection = await pool.getConnection();
  try {
    await connection.query('SELECT 1');
  } finally {
    connection.release();
  }
}
