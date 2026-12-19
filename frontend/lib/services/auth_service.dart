
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'token_service.dart';
import 'api_config.dart';

class AuthService {
  static const String baseUrl = ApiConfig.baseUrl;

  final TokenService _tokenService = TokenService();

  // ============================================================
  // LOGIN
  // ============================================================

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      final Map<String, dynamic> result =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final token = data['token'] as String?;

        if (token == null || token.isEmpty) {
          throw Exception('Token autentikasi tidak ditemukan.');
        }

        await _tokenService.saveToken(token);

        return result;
      }

      throw Exception(result['message'] ?? 'Login gagal.');
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi backend.',
      );
    } on FormatException {
      throw Exception('Respons server tidak dapat dibaca.');
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    await _tokenService.clearToken();
  }

  // ============================================================
  // MENGAMBIL TOKEN
  // ============================================================

  Future<String?> getToken() async {
    return await _tokenService.getToken();
  }
}