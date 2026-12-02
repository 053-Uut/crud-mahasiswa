import 'package:flutter_test/flutter_test.dart';

import 'package:crud_mahasiswa_mobile/models/mahasiswa.dart';
import 'package:crud_mahasiswa_mobile/services/mahasiswa_service.dart';

/// Uji integrasi nyata: Flutter -> REST API -> MySQL.
///
/// Jalankan backend terlebih dahulu, lalu:
/// flutter test test/api_integration_test.dart --dart-define=RUN_API_TEST=true
///
/// Tanpa flag tersebut, pengujian ini dilewati agar `flutter test` biasa
/// tetap bisa berjalan tanpa membutuhkan server.
const bool _runApiTest = bool.fromEnvironment('RUN_API_TEST');

void main() {
  group('Integrasi MahasiswaService dengan REST API', () {
    final service = MahasiswaService();
    int? createdId;

    tearDown(() async {
      if (createdId != null) {
        try {
          await service.delete(createdId!);
        } catch (_) {
          // Data mungkin sudah dihapus di dalam skenario pengujian.
        }
        createdId = null;
      }
    });

    test(
      'alur CRUD lengkap berhasil melalui REST API',
      () async {
        final npm = '9${DateTime.now().millisecondsSinceEpoch % 1000000000}';

        // CREATE
        final created = await service.create(
          Mahasiswa(
            id: 0,
            npm: npm,
            nama: 'Mahasiswa Integrasi Flutter',
            jenisKelamin: 'Perempuan',
            programStudi: 'Informatika',
            semester: 2,
          ),
        );
        createdId = created.id;
        expect(created.id, greaterThan(0));
        expect(created.npm, npm);
        expect(created.nama, 'Mahasiswa Integrasi Flutter');

        // READ (daftar)
        final daftar = await service.getAll();
        expect(daftar.any((item) => item.id == created.id), isTrue);

        // UPDATE
        final diperbarui = await service.update(
          Mahasiswa(
            id: created.id,
            npm: npm,
            nama: 'Mahasiswa Integrasi Diperbarui',
            jenisKelamin: 'Perempuan',
            programStudi: 'Teknik Sipil',
            semester: 6,
          ),
        );
        expect(diperbarui.nama, 'Mahasiswa Integrasi Diperbarui');
        expect(diperbarui.programStudi, 'Teknik Sipil');
        expect(diperbarui.semester, 6);

        // DELETE
        await service.delete(created.id);
        createdId = null;

        final setelahHapus = await service.getAll();
        expect(setelahHapus.any((item) => item.id == created.id), isFalse);
      },
      skip: _runApiTest ? false : 'Jalankan dengan --dart-define=RUN_API_TEST=true dan backend aktif.',
    );
  });
}
