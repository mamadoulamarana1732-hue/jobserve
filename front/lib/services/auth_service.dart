import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl = 'http://localhost:8091';

  final _storage = const FlutterSecureStorage();

  Future<void> login(String email, String password) async {
    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl/api/user/login'), // ✅ chemin réel de ton back
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': email,
          'password': password,
        }),
      )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final token = data['token'] ?? data['accessToken'] ?? data['jwt'];
        if (token == null) {
          throw Exception('Token introuvable : ${response.body}');
        }
        await _storage.write(key: 'token', value: token as String);
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('E-mail ou mot de passe incorrect');
      } else {
        throw Exception('Erreur ${response.statusCode} : ${response.body}');
      }
    } on TimeoutException {
      throw Exception("Le serveur ne répond pas. Vérifie qu'il est lancé.");
    } on http.ClientException catch (e) {
      throw Exception('Impossible de joindre le serveur : $e');
    }
  }

  Future<String?> getToken() async {
    final token = await _storage.read(key: 'token');
    if (token == null) return null;
    if (_isExpired(token)) {
      await logout();
      return null;
    }
    return token;
  }

  Future<bool> isLoggedIn() async => (await getToken()) != null;

  Future<void> logout() => _storage.delete(key: 'token');

  bool _isExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final payload =
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final exp = (jsonDecode(payload)['exp'] as num?)?.toInt();
      if (exp == null) return false;
      return DateTime.now()
          .isAfter(DateTime.fromMillisecondsSinceEpoch(exp * 1000));
    } catch (_) {
      return true;
    }
  }
}