/// Model data mahasiswa yang dipakai di seluruh aplikasi.
class Mahasiswa {
  final int id;
  final String npm;
  final String nama;
  final String jenisKelamin;
  final String programStudi;
  final int semester;

  const Mahasiswa({
    required this.id,
    required this.npm,
    required this.nama,
    required this.jenisKelamin,
    required this.programStudi,
    required this.semester,
  });

  /// Mengubah JSON dari REST API menjadi objek [Mahasiswa].
  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    return Mahasiswa(
      id: (json['id'] as num?)?.toInt() ?? 0,
      npm: json['npm']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      jenisKelamin: json['jenisKelamin']?.toString() ?? '',
      programStudi: json['programStudi']?.toString() ?? '',
      semester: (json['semester'] as num?)?.toInt() ?? 0,
    );
  }

  /// Mengubah objek menjadi JSON untuk dikirim ke REST API.
  Map<String, dynamic> toJson() {
    return {
      'npm': npm,
      'nama': nama,
      'jenisKelamin': jenisKelamin,
      'programStudi': programStudi,
      'semester': semester,
    };
  }

  /// Inisial nama untuk ditampilkan pada avatar kartu.
  String get inisial {
    final bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return '?';
    if (bagian.length == 1) return bagian.first.substring(0, 1).toUpperCase();
    return (bagian.first.substring(0, 1) + bagian.last.substring(0, 1))
        .toUpperCase();
  }
}
