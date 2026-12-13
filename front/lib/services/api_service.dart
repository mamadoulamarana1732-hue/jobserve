import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/offer.dart';
import '../models/company.dart';
import '../models/application.dart';
import '../models/user.dart';
import 'auth_service.dart';

class ApiService {
  final _auth = AuthService();

  /// En-têtes avec le token JWT (s'il existe et n'est pas expiré).
  Future<Map<String, String>> _headers() async {
    final token = await _auth.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Message d'erreur clair selon le code HTTP.
  Exception _error(http.Response res) {
    if (res.statusCode == 401) {
      return Exception('Session expirée ou non connecté (401). Reconnecte-toi.');
    }
    if (res.statusCode == 403) {
      return Exception("Action non autorisée (403).");
    }
    return Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  bool _ok(http.Response res) =>
      res.statusCode == 200 || res.statusCode == 201;

  // ---------------------------------------------------------------- OFFERS

  // GET /api/offer
  Future<List<Offer>> fetchOffers() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/offer'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => Offer.fromJson(e)).toList();
    }
    throw _error(res);
  }

  // GET /api/offer/{id}
  Future<Offer> fetchOfferById(int id) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/offer/$id'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      return Offer.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }

  // POST /api/offer
  Future<Offer> createOffer(Offer offer) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/offer'),
      headers: await _headers(),
      body: jsonEncode(offer.toJson()),
    );

    if (_ok(res)) {
      return Offer.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }

  // PUT /api/offer/{id}
  Future<Offer> updateOffer(int id, Offer offer) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/offer/$id'),
      headers: await _headers(),
      body: jsonEncode(offer.toJson()),
    );

    if (_ok(res)) {
      return Offer.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }

  // DELETE /api/offer/{id}
  Future<bool> deleteOffer(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/offer/$id'),
      headers: await _headers(),
    );

    if (res.statusCode == 200 || res.statusCode == 204) {
      return res.body.isEmpty || jsonDecode(res.body) == true;
    }
    throw _error(res);
  }

  // ----------------------------------------------------------- APPLICATIONS

  // GET /api/application
  Future<List<Application>> fetchApplications() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/application'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => Application.fromJson(e)).toList();
    }
    throw _error(res);
  }

  // GET /api/application/{id}
  Future<Application> fetchApplicationById(int id) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/application/$id'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      return Application.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }

  // POST /api/application
  Future<void> createApplication({
    required int offerId,
    required int statusId,
    required DateTime appliedForAt,
  }) async {
    // Format aaaa-MM-jj, accepté par parseDate côté Spring
    final date = appliedForAt.toIso8601String().substring(0, 10);

    final res = await http.post(
      Uri.parse('$baseUrl/api/application'),
      headers: await _headers(),
      body: jsonEncode({
        'appliedForAt': date,
        'statusId': statusId.toString(), // le DTO attend un texte
        'applicationId': offerId, // id de l'offre à rattacher
      }),
    );

    if (!_ok(res)) throw _error(res);
  }

  // --------------------------------------------------------------- COMPANIES

  // GET /api/company
  Future<List<Company>> fetchCompanies() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/company'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => Company.fromJson(e)).toList();
    }
    throw _error(res);
  }

  // GET /api/company/{id}
  Future<Company> fetchCompanyById(int id) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/company/$id'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      return Company.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }

  // POST /api/company
  Future<Company> createCompany(Company company) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/company'),
      headers: await _headers(),
      body: jsonEncode(company.toJson()),
    );

    if (_ok(res)) {
      return Company.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }

  // PUT /api/company/{id}
  Future<Company> updateCompany(Company company) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/company/${company.id}'),
      headers: await _headers(),
      body: jsonEncode(company.toJson()),
    );

    if (_ok(res)) {
      return Company.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }

  // DELETE /api/company/{id}
  Future<bool> deleteCompany(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/company/$id'),
      headers: await _headers(),
    );

    if (res.statusCode == 200 || res.statusCode == 204) {
      return res.body.isEmpty || jsonDecode(res.body) == true;
    }
    throw _error(res);
  }

  // ------------------------------------------------------------------- USER

  // POST /api/user (inscription, route publique : pas besoin de token)
  Future<User> createUser(User user) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/user'),
      headers: await _headers(),
      body: jsonEncode(user.toJson()),
    );

    if (_ok(res)) {
      return User.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw _error(res);
  }
}