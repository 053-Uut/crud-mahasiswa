import { z } from 'zod';

/**
 * Aturan validasi input mahasiswa.
 * Pesan error memakai bahasa Indonesia agar mudah ditampilkan di aplikasi.
 */
export const mahasiswaSchema = z.object({
  npm: z
    .string({ required_error: 'NPM wajib diisi' })
    .trim()
    .regex(/^\d{5,20}$/, 'NPM harus berupa angka sebanyak 5 sampai 20 digit'),
  nama: z
    .string({ required_error: 'Nama wajib diisi' })
    .trim()
    .min(3, 'Nama minimal 3 karakter')
    .max(100, 'Nama maksimal 100 karakter'),
  jenisKelamin: z.enum(['Laki-laki', 'Perempuan'], {
    required_error: 'Jenis kelamin wajib dipilih',
    invalid_type_error: 'Jenis kelamin harus Laki-laki atau Perempuan',
  }),
  programStudi: z
    .string({ required_error: 'Program studi wajib diisi' })
    .trim()
    .min(2, 'Program studi minimal 2 karakter')
    .max(100, 'Program studi maksimal 100 karakter'),
  semester: z.coerce
    .number({ required_error: 'Semester wajib diisi', invalid_type_error: 'Semester harus berupa angka' })
    .int('Semester harus berupa bilangan bulat')
    .min(1, 'Semester minimal 1')
    .max(14, 'Semester maksimal 14'),
});

export type MahasiswaInput = z.infer<typeof mahasiswaSchema>;

/** Mengubah error Zod menjadi daftar field + pesan yang mudah dibaca frontend. */
export function formatZodErrors(error: z.ZodError) {
  return error.issues.map((issue) => ({
    field: issue.path.join('.'),
    message: issue.message,
  }));
}
