class Company {
  final int id;
  String name;
  String? city;
  final DateTime createdAt;

  Company({
    required this.id,
    required this.name,
    this.city,
    required this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: json['id'],
    name: json['name'],
    city: json['city'],
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'city': city,
  };
}