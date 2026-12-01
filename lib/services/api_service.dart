import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/catatan.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Semua komunikasi ke RESTful API Laravel (Vercel) ada di sini.
/// Flutter TIDAK mengakses Supabase secara langsung.
class ApiService {
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Uri _uri([String path = '']) => Uri.parse('$baseUrl/catatan$path');

  /// Menjalankan request + menangani error jaringan & status code.
  static Future<http.Response> _kirim(
      Future<http.Response> Function() panggil) async {
    late http.Response res;
    try {
      res = await panggil().timeout(const Duration(seconds: 25));
    } on SocketException {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
    } on TimeoutException {
      throw ApiException('Server terlalu lama merespons. Coba lagi.');
    } on http.ClientException {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return res;
    throw ApiException(_pesanError(res));
  }

  static String _pesanError(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map) {
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          return errors.values
              .expand((e) => e is List ? e : [e])
              .map((e) => e.toString())
              .join('\n');
        }
        if (body['message'] != null) return body['message'].toString();
      }
    } catch (_) {}
    return 'Terjadi kesalahan server (kode ${res.statusCode}).';
  }

  static dynamic _decode(http.Response res) {
    try {
      return jsonDecode(res.body);
    } on FormatException {
      throw ApiException('Respons server tidak valid.');
    }
  }

  // GET /api/catatan
  static Future<List<Catatan>> getAll() async {
    final res = await _kirim(() => http.get(_uri(), headers: _headers));
    final body = _decode(res);
    final list = (body['data'] as List?) ?? [];
    return list
        .map((e) => Catatan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // GET /api/catatan/{id}
  static Future<Catatan> getById(int id) async {
    final res = await _kirim(() => http.get(_uri('/$id'), headers: _headers));
    final body = _decode(res);
    return Catatan.fromJson(body['data'] as Map<String, dynamic>);
  }

  // POST /api/catatan
  static Future<void> create({
    required String judul,
    required String isi,
    required String tanggal,
    required String kategori,
  }) async {
    await _kirim(() => http.post(
          _uri(),
          headers: _headers,
          body: jsonEncode({
            'judul': judul,
            'isi': isi,
            'tanggal': tanggal,
            'kategori': kategori,
          }),
        ));
  }

  // PUT /api/catatan/{id}
  static Future<void> update(
    int id, {
    required String judul,
    required String isi,
    required String tanggal,
    required String kategori,
  }) async {
    await _kirim(() => http.put(
          _uri('/$id'),
          headers: _headers,
          body: jsonEncode({
            'judul': judul,
            'isi': isi,
            'tanggal': tanggal,
            'kategori': kategori,
          }),
        ));
  }

  // DELETE /api/catatan/{id}
  static Future<void> delete(int id) async {
    await _kirim(() => http.delete(_uri('/$id'), headers: _headers));
  }
}
