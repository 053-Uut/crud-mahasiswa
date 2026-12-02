import 'package:flutter/foundation.dart';

import '../constants/program_studi.dart';
import '../models/mahasiswa.dart';
import '../services/api_exception.dart';
import '../services/mahasiswa_service.dart';

/// Sumber data tunggal untuk Dashboard dan halaman Data Mahasiswa.
///
/// Semua data berasal dari REST API. Setelah operasi tambah/edit/hapus,
/// panggil [load] agar kedua halaman ikut memperbarui tampilan.
class MahasiswaStore extends ChangeNotifier {
  MahasiswaStore({MahasiswaService? service})
    : _service = service ?? MahasiswaService();

  final MahasiswaService _service;

  List<Mahasiswa> _items = const [];
  bool _isLoading = true;
  String? _error;

  List<Mahasiswa> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasData => _items.isNotEmpty;

  /// Memuat seluruh data mahasiswa dari API.
  /// Mengembalikan pesan error (jika ada) agar pemanggil bisa menampilkan notifikasi.
  Future<String?> load({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final data = await _service.getAll();
      _items = data;
      _isLoading = false;
      _error = null;
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      _isLoading = false;
      if (_items.isEmpty) _error = error.message;
      notifyListeners();
      return error.message;
    } catch (_) {
      _isLoading = false;
      const message = 'Terjadi kesalahan saat memuat data mahasiswa.';
      if (_items.isEmpty) _error = message;
      notifyListeners();
      return message;
    }
  }

  /// Tiga pilihan program studi yang dipakai form dan filter.
  List<String> get programStudiOptions => opsiProgramStudi;

  /// Daftar semester yang tersedia pada data API, diurutkan naik.
  List<int> get semesterOptions {
    final options = _items.map((item) => item.semester).toSet().toList()
      ..sort();
    return options;
  }

  /// Menghapus data melalui API lalu memuat ulang daftar.
  Future<void> delete(int id) async {
    await _service.delete(id);
    await load(showLoading: false);
  }
}
