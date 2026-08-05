class Location {
  final String id;
  final String type;
  final String code;
  final String name;
  final int created;

  Location({
    required this.id,
    required this.type,
    required this.code,
    required this.name,
    required this.created,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'code': code,
    'name': name,
    'created': created,
  };

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    id: json['id'],
    type: json['type'],
    code: json['code'],
    name: json['name'] ?? '',
    created: json['created'],
  );

  Location copyWith({String? name, String? type, String? code}) => Location(
    id: id,
    type: type ?? this.type,
    code: code ?? this.code,
    name: name ?? this.name,
    created: created,
  );
}
