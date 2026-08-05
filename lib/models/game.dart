import 'borrow.dart';

class Game {
  final String id;
  final String barcode;
  final String title;
  final String platform;
  final String cover;
  final String locationId;
  final Borrow? borrow;
  final BorrowedFrom? borrowedFrom;
  final int created;
  final bool completed;
  final String? completedDate;
  final int hoursPlayed;
  final String? lastPlayed;

  Game({
    required this.id,
    required this.barcode,
    required this.title,
    required this.platform,
    required this.cover,
    required this.locationId,
    this.borrow,
    this.borrowedFrom,
    required this.created,
    this.completed = false,
    this.completedDate,
    this.hoursPlayed = 0,
    this.lastPlayed,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'barcode': barcode,
    'title': title,
    'platform': platform,
    'cover': cover,
    'locationId': locationId,
    'borrow': borrow?.toJson(),
    'borrowedFrom': borrowedFrom?.toJson(),
    'created': created,
    'completed': completed,
    'completedDate': completedDate,
    'hoursPlayed': hoursPlayed,
    'lastPlayed': lastPlayed,
  };

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: json['id'],
    barcode: json['barcode'] ?? '',
    title: json['title'],
    platform: json['platform'] ?? 'Other',
    cover: json['cover'] ?? '',
    locationId: json['locationId'],
    borrow: json['borrow'] != null ? Borrow.fromJson(json['borrow']) : null,
    borrowedFrom: json['borrowedFrom'] != null ? BorrowedFrom.fromJson(json['borrowedFrom']) : null,
    created: json['created'],
    completed: json['completed'] ?? false,
    completedDate: json['completedDate'],
    hoursPlayed: json['hoursPlayed'] ?? 0,
    lastPlayed: json['lastPlayed'],
  );

  Game copyWith({Borrow? borrow, BorrowedFrom? borrowedFrom, bool? completed, String? completedDate, int? hoursPlayed, String? lastPlayed}) => Game(
    id: id,
    barcode: barcode,
    title: title,
    platform: platform,
    cover: cover,
    locationId: locationId,
    borrow: borrow ?? this.borrow,
    borrowedFrom: borrowedFrom ?? this.borrowedFrom,
    created: created,
    completed: completed ?? this.completed,
    completedDate: completedDate ?? this.completedDate,
    hoursPlayed: hoursPlayed ?? this.hoursPlayed,
    lastPlayed: lastPlayed ?? this.lastPlayed,
  );
}
