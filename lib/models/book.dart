import 'borrow.dart';

class Book {
  final String id;
  final String isbn;
  final String codeType;
  final String title;
  final String author;
  final String type;
  final String cover;
  final String locationId;
  final Borrow? borrow;
  final BorrowedFrom? borrowedFrom;
  final int created;
  final int currentPage;
  final int currentChapter;
  final String? lastRead;

  Book({
    required this.id,
    required this.isbn,
    required this.codeType,
    required this.title,
    required this.author,
    required this.type,
    required this.cover,
    required this.locationId,
    this.borrow,
    this.borrowedFrom,
    required this.created,
    this.currentPage = 0,
    this.currentChapter = 0,
    this.lastRead,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'isbn': isbn,
    'codeType': codeType,
    'title': title,
    'author': author,
    'type': type,
    'cover': cover,
    'locationId': locationId,
    'borrow': borrow?.toJson(),
    'borrowedFrom': borrowedFrom?.toJson(),
    'created': created,
    'currentPage': currentPage,
    'currentChapter': currentChapter,
    'lastRead': lastRead,
  };

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id: json['id'],
    isbn: json['isbn'],
    codeType: json['codeType'] ?? 'ISBN',
    title: json['title'],
    author: json['author'] ?? '',
    type: json['type'] ?? 'Book',
    cover: json['cover'] ?? '',
    locationId: json['locationId'],
    borrow: json['borrow'] != null ? Borrow.fromJson(json['borrow']) : null,
    borrowedFrom: json['borrowedFrom'] != null ? BorrowedFrom.fromJson(json['borrowedFrom']) : null,
    created: json['created'],
    currentPage: json['currentPage'] ?? 0,
    currentChapter: json['currentChapter'] ?? 0,
    lastRead: json['lastRead'],
  );

  Book copyWith({Borrow? borrow, BorrowedFrom? borrowedFrom, int? currentPage, int? currentChapter, String? lastRead}) => Book(
    id: id,
    isbn: isbn,
    codeType: codeType,
    title: title,
    author: author,
    type: type,
    cover: cover,
    locationId: locationId,
    borrow: borrow ?? this.borrow,
    borrowedFrom: borrowedFrom ?? this.borrowedFrom,
    created: created,
    currentPage: currentPage ?? this.currentPage,
    currentChapter: currentChapter ?? this.currentChapter,
    lastRead: lastRead ?? this.lastRead,
  );
}
