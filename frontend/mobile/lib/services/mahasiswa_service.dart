import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/mahasiswa.dart';
import 'api_exception.dart';

/// Service untuk seluruh komunikasi dengan REST API mahasiswa.
class MahasiswaService {
  MahasiswaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 15);
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=utf-8',
    'Accept': 'application/json',
  };

  /// GET /api/mahasiswa
  Future<List<Mahasiswa>> getAll() async {
    final json = await _request('GET', '/mahasiswa');
    final data = json['data'];

    if (data is! List) {
      throw const ApiException('Format data dari server tidak sesuai');
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(Mahasiswa.fromJson)
        .toList(growable: false);
  }

  /// GET /api/mahasiswa/:id
  Future<Mahasiswa> getById(int id) async {
    final json = await _request('GET', '/mahasiswa/$id');
    return _parseSingle(json);
  }

  /// POST /api/mahasiswa
  Future<Mahasiswa> create(Mahasiswa mahasiswa) async {
    final json = await _request('POST', '/mahasiswa', body: mahasiswa.toJson());
    return _parseSingle(json);
  }

  /// PUT /api/mahasiswa/:id
  Future<Mahasiswa> update(Mahasiswa mahasiswa) async {
    final json = await _request(
      'PUT',
      '/mahasiswa/${mahasiswa.id}',
      body: mahasiswa.toJson(),
    );
    return _parseSingle(json);
  }

  /// DELETE /api/mahasiswa/:id
  Future<void> delete(int id) async {
    await _request('DELETE', '/mahasiswa/$id');
  }

  Mahasiswa _parseSingle(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Format data dari server tidak sesuai');
    }
    return Mahasiswa.fromJson(data);
  }

  /// Fungsi umum untuk memanggil endpoint dan menangani error.
  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: _headers)
              .timeout(_timeout);
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: _headers, body: jsonEncode(body))
              .timeout(_timeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: _headers, body: jsonEncode(body))
              .timeout(_timeout);
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: _headers)
              .timeout(_timeout);
          break;
        default:
          throw const ApiException('Metode HTTP tidak didukung');
      }
    } on TimeoutException {
      throw const ApiException(
        'Waktu koneksi habis. Pastikan server backend berjalan.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Pastikan backend berjalan di http://localhost:3000.',
      );
    } catch (error) {
      if (error is ApiException) rethrow;
      throw const ApiException('Terjadi kesalahan saat menghubungi server.');
    }

    Map<String, dynamic>? json;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) json = decoded;
    } catch (_) {
      json = null;
    }

    final sukses = response.statusCode >= 200 && response.statusCode < 300;
    if (!sukses) {
      final message =
          json?['message']?.toString() ??
          'Permintaan gagal (kode ${response.statusCode})';
      throw ApiException(
        message,
        statusCode: response.statusCode,
        fieldErrors: _parseFieldErrors(json?['errors']),
      );
    }

    if (json == null) {
      throw const ApiException('Respons server tidak valid.');
    }
    return json;
  }

  /// Mengambil detail error validasi per field dari backend.
  Map<String, String> _parseFieldErrors(dynamic errors) {
    if (errors is! List) return const {};

    final result = <String, String>{};
    for (final item in errors) {
      if (item is Map) {
        final field = item['field']?.toString();
        final message = item['message']?.toString();
        if (field != null && message != null) result[field] = message;
      }
    }
    return result;
  }
}
