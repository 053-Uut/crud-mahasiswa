
import { and, asc, eq, like, or, sql } from 'drizzle-orm';
import { db } from '../db/index.js';
import { mahasiswa, type Mahasiswa, type NewMahasiswa } from '../db/schema.js';
import { HttpError } from '../utils/HttpError.js';

/**
 * Service berisi seluruh logika database.
 * Controller tidak langsung memanggil Drizzle agar kode mudah dirawat.
 */
export const mahasiswaService = {
  async findAll(search?: string): Promise<Mahasiswa[]> {
    const keyword = search?.trim();

    if (!keyword) {
      return db
        .select()
        .from(mahasiswa)
        .orderBy(asc(mahasiswa.npm));
    }

    const pattern = `%${keyword}%`;
    return db
      .select()
      .from(mahasiswa)
      .where(or(like(mahasiswa.nama, pattern), like(mahasiswa.npm, pattern)))
      .orderBy(asc(mahasiswa.npm));
  },

  async findById(id: number): Promise<Mahasiswa> {
    const rows = await db
      .select()
      .from(mahasiswa)
      .where(eq(mahasiswa.id, id))
      .limit(1);

    if (rows.length === 0) {
      throw new HttpError(404, `Mahasiswa dengan id ${id} tidak ditemukan`);
    }

    return rows[0];
  },

  async create(payload: NewMahasiswa): Promise<Mahasiswa> {
    await this.ensureNpmAvailable(payload.npm);

    try {
      const result = await db.insert(mahasiswa).values(payload);
      const insertId = Number(result[0].insertId);
      return await this.findById(insertId);
    } catch (error) {
      throw this.mapDatabaseError(error);
    }
  },

  async update(id: number, payload: NewMahasiswa): Promise<Mahasiswa> {
    await this.findById(id);
    await this.ensureNpmAvailable(payload.npm, id);

    try {
      await db
        .update(mahasiswa)
        .set(payload)
        .where(eq(mahasiswa.id, id));

      return await this.findById(id);
    } catch (error) {
      throw this.mapDatabaseError(error);
    }
  },

  async remove(id: number): Promise<Mahasiswa> {
    const existing = await this.findById(id);

    await db
      .delete(mahasiswa)
      .where(eq(mahasiswa.id, id));

    return existing;
  },

  /** Memastikan NPM belum dipakai mahasiswa lain. */
  async ensureNpmAvailable(npm: string, exceptId?: number): Promise<void> {
    const condition =
      exceptId === undefined
        ? eq(mahasiswa.npm, npm)
        : and(
            eq(mahasiswa.npm, npm),
            sql`${mahasiswa.id} <> ${exceptId}`
          );

    const rows = await db
      .select({ id: mahasiswa.id })
      .from(mahasiswa)
      .where(condition)
      .limit(1);

    if (rows.length > 0) {
      throw new HttpError(
        409,
        `NPM ${npm} sudah terdaftar. Gunakan NPM lain.`
      );
    }
  },

  /** Menerjemahkan error MySQL menjadi pesan yang ramah pengguna. */
  mapDatabaseError(error: unknown): HttpError {
    const mysqlError = error as { code?: string; errno?: number };

    if (mysqlError?.code === 'ER_DUP_ENTRY') {
      return new HttpError(
        409,
        'NPM sudah terdaftar. Gunakan NPM lain.'
      );
    }

    if (mysqlError?.code === 'ER_NO_SUCH_TABLE') {
      return new HttpError(
        500,
        'Tabel mahasiswa belum tersedia. Jalankan migrasi database terlebih dahulu.'
      );
    }

    return new HttpError(
      500,
      'Terjadi kesalahan pada database'
    );
  },
};
