import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/offer.dart';
import '../models/company.dart';
import '../models/application.dart';
import '../models/user.dart';

class ApiService {
  static const _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // GET /api/offer
  Future<List<Offer>> fetchOffers() async {
    final res = await http.get(Uri.parse('$baseUrl/api/offer'));

    if (res.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => Offer.fromJson(e)).toList();
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // GET /api/offer/{id}
  Future<Offer> fetchOfferById(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/api/offer/$id'));

    if (res.statusCode == 200) {
      return Offer.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // POST /api/offer
  Future<Offer> createOffer(Offer offer) async {
    final body = jsonEncode(offer.toJson());

    final res = await http.post(
      Uri.parse('$baseUrl/api/offer'),
      headers: _headers,
      body: body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return Offer.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // PUT /api/offer/{id}
  Future<Offer> updateOffer(int id, Offer offer) async {
    final body = jsonEncode(offer.toJson());

    final res = await http.put(
      Uri.parse('$baseUrl/api/offer/$id'),
      headers: _headers,
      body: body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return Offer.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // DELETE /api/offer/{id}
  Future<bool> deleteOffer(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/api/offer/$id'));

    if (res.statusCode == 200) {
      return jsonDecode(res.body) == true;
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // GET /api/application
  Future<List<Application>> fetchApplications() async {
    final res = await http.get(Uri.parse('$baseUrl/api/application'));

    if (res.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => Application.fromJson(e)).toList();
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // GET /api/application/{id}
  Future<Application> fetchApplicationById(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/api/application/$id'));

    if (res.statusCode == 200) {
      return Application.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // GET /api/company
  Future<List<Company>> fetchCompanies() async {
    final res = await http.get(Uri.parse('$baseUrl/api/company'));

    if (res.statusCode == 200) {
      final List data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => Company.fromJson(e)).toList();
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // GET /api/company/{id}
  Future<Company> fetchCompanyById(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/api/company/$id'));

    if (res.statusCode == 200) {
      return Company.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // POST /api/company
  Future<Company> createCompany(Company company) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/company'),
      headers: _headers,
      body: jsonEncode(company.toJson()),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return Company.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // PUT /api/company/{id}  (AJOUTÉ)
  Future<Company> updateCompany(Company company) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/company/${company.id}'),
      headers: _headers,
      body: jsonEncode(company.toJson()),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return Company.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // DELETE /api/company/{id}
  Future<bool> deleteCompany(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/api/company/$id'));

    if (res.statusCode == 200 || res.statusCode == 204) {
      return res.body.isEmpty || jsonDecode(res.body) == true;
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
  }

  // POST /api/user
  Future<User> createUser(User user) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/user'),
      headers: _headers,
      body: jsonEncode(user.toJson()),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return User.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }

    throw Exception('Erreur ${res.statusCode} : ${res.body}');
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
      headers: _headers,
      body: jsonEncode({
        'appliedForAt': date,
        'statusId': statusId.toString(), // le DTO attend un texte
        'applicationId': offerId,        // id de l'offre à rattacher
      }),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Erreur ${res.statusCode} : ${res.body}');
    }
  }
}