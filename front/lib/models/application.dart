const noApplication = 'Pas de candidature';

const applicationStatuses = [
  noApplication,
  'Postulé',
  'Relancé',
  'Entretien',
  'Offre reçue',
  'Accepté',
  'Refusé',
  'Abandonné',
];

class Application {
  final int id;
  String status;
  final DateTime appliedForAt;
  final DateTime createdAt;
  DateTime lastUpdatedAt;

  Application({
    required this.id,
    required this.status,
    required this.appliedForAt,
    required this.createdAt,
    required this.lastUpdatedAt,
  });

  factory Application.fromJson(Map<String, dynamic> json) => Application(
    id: json['id'],
    status: json['status'] is Map
        ? json['status']['title']
        : (json['status'] ?? noApplication),
    appliedForAt:
    DateTime.tryParse(json['appliedForAt'] ?? '') ?? DateTime.now(),
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    lastUpdatedAt:
    DateTime.tryParse(json['lastUpdatedAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'status': status,
    'appliedForAt': appliedForAt.toIso8601String(),
  };
}