import 'package:flutter_test/flutter_test.dart';

import 'package:crud_mahasiswa_mobile/models/mahasiswa.dart';

void main() {
  group('Model Mahasiswa', () {
    test('fromJson membaca data dari REST API dengan benar', () {
      final mahasiswa = Mahasiswa.fromJson({
        'id': 1,
        'npm': '2210012345',
        'nama': 'Ahmad Fauzi',
        'jenisKelamin': 'Laki-laki',
        'programStudi': 'Informatika',
        'semester': 3,
      });

      expect(mahasiswa.id, 1);
      expect(mahasiswa.npm, '2210012345');
      expect(mahasiswa.nama, 'Ahmad Fauzi');
      expect(mahasiswa.jenisKelamin, 'Laki-laki');
      expect(mahasiswa.programStudi, 'Informatika');
      expect(mahasiswa.semester, 3);
    });

    test('toJson menghasilkan payload yang sesuai kontrak API', () {
      const mahasiswa = Mahasiswa(
        id: 2,
        npm: '2210098765',
        nama: 'Siti Aminah',
        jenisKelamin: 'Perempuan',
        programStudi: 'Teknik Sipil',
        semester: 5,
      );

      expect(mahasiswa.toJson(), {
        'npm': '2210098765',
        'nama': 'Siti Aminah',
        'jenisKelamin': 'Perempuan',
        'programStudi': 'Teknik Sipil',
        'semester': 5,
      });
    });

    test('inisial mengambil huruf depan nama depan dan belakang', () {
      const mahasiswa = Mahasiswa(
        id: 3,
        npm: '2210000001',
        nama: 'Ahmad Fauzi',
        jenisKelamin: 'Laki-laki',
        programStudi: 'Informatika',
        semester: 1,
      );

      expect(mahasiswa.inisial, 'AF');
    });
  });
}
