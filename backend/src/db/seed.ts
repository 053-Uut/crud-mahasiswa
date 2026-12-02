import { db, pool } from './index.js';
import { mahasiswa } from './schema.js';

/**
 * Data contoh untuk keperluan demonstrasi.
 * Jalankan dengan: npm run db:seed
 * Script aman dijalankan berulang: data tidak ditambahkan jika tabel sudah terisi.
 *
 * Catatan: file ini hanya berisi data fiktif untuk repository.
 * Data mahasiswa asli hanya disimpan di database lokal dan tidak di-commit.
 */
const dataContoh = [
  {
    npm: '2210012345',
    nama: 'Ahmad Fauzi',
    jenisKelamin: 'Laki-laki' as const,
    programStudi: 'Informatika',
    semester: 3,
  },
  {
    npm: '2210012346',
    nama: 'Siti Aminah',
    jenisKelamin: 'Perempuan' as const,
    programStudi: 'Teknik Industri',
    semester: 5,
  },
  {
    npm: '2210012347',
    nama: 'Budi Santoso',
    jenisKelamin: 'Laki-laki' as const,
    programStudi: 'Teknik Sipil',
    semester: 2,
  },
  {
    npm: '2210012348',
    nama: 'Dewi Lestari',
    jenisKelamin: 'Perempuan' as const,
    programStudi: 'Informatika',
    semester: 4,
  },
  {
    npm: '2210012349',
    nama: 'Rizky Pratama',
    jenisKelamin: 'Laki-laki' as const,
    programStudi: 'Informatika',
    semester: 1,
  },
];

async function seed() {
  const existing = await db.select({ id: mahasiswa.id }).from(mahasiswa).limit(1);

  if (existing.length > 0) {
    console.log('[SEED] Tabel mahasiswa sudah berisi data, seed dilewati.');
    return;
  }

  await db.insert(mahasiswa).values(dataContoh);
  console.log(`[SEED] ${dataContoh.length} data mahasiswa contoh berhasil ditambahkan.`);
}

seed()
  .catch((error) => {
    console.error('[SEED] Gagal menambahkan data contoh:', error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await pool.end();
  });
