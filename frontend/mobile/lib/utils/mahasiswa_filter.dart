import '../models/mahasiswa.dart';

/// Menyaring daftar mahasiswa berdasarkan kata kunci, program studi, dan semester.
///
/// Kata kunci dicocokkan dengan nama atau NPM (tidak peka huruf besar/kecil).
List<Mahasiswa> filterMahasiswa(
  List<Mahasiswa> items, {
  String query = '',
  String? programStudi,
  int? semester,
}) {
  final keyword = query.trim().toLowerCase();

  return items
      .where((item) {
        final cocokPencarian =
            keyword.isEmpty ||
            item.nama.toLowerCase().contains(keyword) ||
            item.npm.toLowerCase().contains(keyword);
        final cocokProdi =
            programStudi == null || item.programStudi == programStudi;
        final cocokSemester = semester == null || item.semester == semester;

        return cocokPencarian && cocokProdi && cocokSemester;
      })
      .toList(growable: false);
}
