import 'package:flutter_test/flutter_test.dart';

import 'package:crud_mahasiswa_mobile/models/mahasiswa.dart';
import 'package:crud_mahasiswa_mobile/utils/mahasiswa_filter.dart';

void main() {
  const daftar = [
    Mahasiswa(
      id: 1,
      npm: '2210012345',
      nama: 'Ahmad Fauzi',
      jenisKelamin: 'Laki-laki',
      programStudi: 'Informatika',
      semester: 3,
    ),
    Mahasiswa(
      id: 2,
      npm: '2210012346',
      nama: 'Siti Aminah',
      jenisKelamin: 'Perempuan',
      programStudi: 'Teknik Sipil',
      semester: 5,
    ),
    Mahasiswa(
      id: 3,
      npm: '2210012347',
      nama: 'Budi Santoso',
      jenisKelamin: 'Laki-laki',
      programStudi: 'Informatika',
      semester: 1,
    ),
  ];

  test('mencari berdasarkan nama tanpa peka huruf besar/kecil', () {
    final hasil = filterMahasiswa(daftar, query: 'ahmad');
    expect(hasil.map((item) => item.id), [1]);
  });

  test('mencari berdasarkan NPM', () {
    final hasil = filterMahasiswa(daftar, query: '2210012346');
    expect(hasil.map((item) => item.id), [2]);
  });

  test('memfilter berdasarkan program studi', () {
    final hasil = filterMahasiswa(daftar, programStudi: 'Informatika');
    expect(hasil.map((item) => item.id), [1, 3]);
  });

  test('memfilter berdasarkan semester', () {
    final hasil = filterMahasiswa(daftar, semester: 5);
    expect(hasil.map((item) => item.id), [2]);
  });

  test('menggabungkan pencarian, program studi, dan semester', () {
    final hasil = filterMahasiswa(
      daftar,
      query: 'budi',
      programStudi: 'Informatika',
      semester: 1,
    );
    expect(hasil.map((item) => item.id), [3]);
  });

  test('mengembalikan daftar kosong jika tidak ada yang cocok', () {
    final hasil = filterMahasiswa(
      daftar,
      query: 'tidak ada',
      programStudi: 'Teknik Industri',
    );
    expect(hasil, isEmpty);
  });
}
