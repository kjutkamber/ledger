import 'borrow.dart';

class Item {
  final String id;
  final String name;
  final String category;
  final String notes;
  final String locationId;
  final Borrow? borrow;
  final int created;

  Item({
    required this.id,
    required this.name,
    required this.category,
    required this.notes,
    required this.locationId,
    this.borrow,
    required this.created,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'notes': notes,
    'locationId': locationId,
    'borrow': borrow?.toJson(),
    'created': created,
  };

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id: json['id'],
    name: json['name'],
    category: json['category'] ?? '',
    notes: json['notes'] ?? '',
    locationId: json['locationId'],
    borrow: json['borrow'] != null ? Borrow.fromJson(json['borrow']) : null,
    created: json['created'],
  );

  Item copyWith({Borrow? borrow}) => Item(
    id: id,
    name: name,
    category: category,
    notes: notes,
    locationId: locationId,
    borrow: borrow,
    created: created,
  );
}
