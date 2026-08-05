import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/location.dart';
import '../models/item.dart';
import '../models/book.dart';
import '../models/game.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Locations
  Future<List<Location>> getLocations() async {
    final str = _prefs?.getString('locations');
    if (str == null) return [];
    final list = jsonDecode(str) as List;
    return list.map((e) => Location.fromJson(e)).toList();
  }

  Future<void> saveLocations(List<Location> locations) async {
    await _prefs?.setString('locations', jsonEncode(locations.map((e) => e.toJson()).toList()));
  }

  // Items
  Future<List<Item>> getItems() async {
    final str = _prefs?.getString('items');
    if (str == null) return [];
    final list = jsonDecode(str) as List;
    return list.map((e) => Item.fromJson(e)).toList();
  }

  Future<void> saveItems(List<Item> items) async {
    await _prefs?.setString('items', jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  // Books
  Future<List<Book>> getBooks() async {
    final str = _prefs?.getString('books');
    if (str == null) return [];
    final list = jsonDecode(str) as List;
    return list.map((e) => Book.fromJson(e)).toList();
  }

  Future<void> saveBooks(List<Book> books) async {
    await _prefs?.setString('books', jsonEncode(books.map((e) => e.toJson()).toList()));
  }

  // Games
  Future<List<Game>> getGames() async {
    final str = _prefs?.getString('games');
    if (str == null) return [];
    final list = jsonDecode(str) as List;
    return list.map((e) => Game.fromJson(e)).toList();
  }

  Future<void> saveGames(List<Game> games) async {
    await _prefs?.setString('games', jsonEncode(games.map((e) => e.toJson()).toList()));
  }

  // Counters
  Future<Map<String, int>> getCounters() async {
    final str = _prefs?.getString('counters');
    if (str == null) return {'box': 0, 'shelf': 0, 'drawer': 0, 'room': 0, 'bin': 0, 'other': 0};
    final map = jsonDecode(str) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, v as int));
  }

  Future<void> saveCounters(Map<String, int> counters) async {
    await _prefs?.setString('counters', jsonEncode(counters));
  }
}
