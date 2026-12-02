import { mysqlTable, int, varchar, mysqlEnum } from 'drizzle-orm/mysql-core';

/**
 * Schema tabel `mahasiswa`.
 * Nama kolom di database menggunakan snake_case,
 * sedangkan di TypeScript menggunakan camelCase.
 */
export const mahasiswa = mysqlTable('mahasiswa', {
  id: int('id').autoincrement().primaryKey(),
  npm: varchar('npm', { length: 20 }).notNull().unique(),
  nama: varchar('nama', { length: 100 }).notNull(),
  jenisKelamin: mysqlEnum('jenis_kelamin', ['Laki-laki', 'Perempuan']).notNull(),
  programStudi: varchar('program_studi', { length: 100 }).notNull(),
  semester: int('semester').notNull(),
});

export type Mahasiswa = typeof mahasiswa.$inferSelect;
export type NewMahasiswa = typeof mahasiswa.$inferInsert;
