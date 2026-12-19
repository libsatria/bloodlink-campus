
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'token_service.dart';
import 'api_config.dart';

class BloodRequestService {
  static const String baseUrl = ApiConfig.baseUrl;

  final TokenService _tokenService = TokenService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _tokenService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Map<String, dynamic>>> getBloodRequests() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/blood-requests'),
        headers: await _getHeaders(),
      );

      final Map<String, dynamic> result =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final requests = data['requests'] as List<dynamic>;

        return requests
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      }

      throw Exception(
        result['message'] ?? 'Gagal mengambil daftar permintaan darah.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi backend.',
      );
    } on FormatException {
      throw Exception('Respons server tidak dapat dibaca.');
    }
  }

  Future<Map<String, dynamic>> createBloodRequest({
    required String golonganDarah,
    required String rhesus,
    required int jumlahUnit,
    required String lokasi,
    String? catatan,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/blood-requests'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'golongan_darah_dibutuhkan': golonganDarah,
          'rhesus_dibutuhkan': rhesus,
          'jumlah_unit': jumlahUnit,
          'lokasi': lokasi.trim(),
          'catatan': catatan?.trim() ?? '',
        }),
      );

      final Map<String, dynamic> result =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 201 && result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;

        return Map<String, dynamic>.from(
          data['request'] as Map,
        );
      }

      throw Exception(
        result['message'] ?? 'Gagal membuat permintaan darah.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi backend.',
      );
    } on FormatException {
      throw Exception('Respons server tidak dapat dibaca.');
    }
  }

  Future<Map<String, dynamic>> getBloodRequestById(
    String id,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/blood-requests/$id'),
        headers: await _getHeaders(),
      );

      final Map<String, dynamic> result =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;

        return Map<String, dynamic>.from(
          data['request'] as Map,
        );
      }

      throw Exception(
        result['message'] ?? 'Gagal mengambil detail permintaan darah.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi backend.',
      );
    } on FormatException {
      throw Exception('Respons server tidak dapat dibaca.');
    }
  }

  Future<void> cancelBloodRequest(String id) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/blood-requests/$id/cancel'),
        headers: await _getHeaders(),
      );

      final Map<String, dynamic> result =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && result['success'] == true) {
        return;
      }

      throw Exception(
        result['message'] ?? 'Gagal membatalkan permintaan darah.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi backend.',
      );
    } on FormatException {
      throw Exception('Respons server tidak dapat dibaca.');
    }
  }
}
