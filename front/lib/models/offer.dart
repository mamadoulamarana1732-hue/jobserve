import 'application.dart';
import 'company.dart';

class Offer {
  final int id;
  String title;
  Company company;
  int rating;
  final int probability;
  bool isSpeculative;
  bool hasConnection;
  bool hasCorrectDiplomaLevel;
  bool gotJobInterview;
  final DateTime createdAt;
  DateTime lastUpdatedAt;
  Application? application;

  Offer({
    required this.id,
    required this.title,
    required this.company,
    required this.rating,
    required this.probability,
    required this.isSpeculative,
    required this.hasConnection,
    required this.hasCorrectDiplomaLevel,
    required this.gotJobInterview,
    required this.createdAt,
    required this.lastUpdatedAt,
    this.application,
  });

  factory Offer.fromJson(Map<String, dynamic> json) => Offer(
    id: json['id'],
    title: json['title'],
    company: Company.fromJson(json['company']),
    rating: json['rating'],
    probability: json['probability'],
    isSpeculative: json['isSpeculative'] ?? false,
    hasConnection: json['hasConnection'] ?? false,
    hasCorrectDiplomaLevel: json['hasCorrectDiplomaLevel'] ?? false,
    gotJobInterview: json['gotJobInterview'] ?? false,
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    lastUpdatedAt:
    DateTime.tryParse(json['lastUpdatedAt'] ?? '') ?? DateTime.now(),
    application: json['application'] != null
        ? Application.fromJson(json['application'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'rating': rating,
    'probability': probability,
    'isSpeculative': isSpeculative,
    'hasConnection': hasConnection,
    'hasCorrectDiplomaLevel': hasCorrectDiplomaLevel,
    'gotJobInterview': gotJobInterview,
    'companyId': company.id,
  };
}