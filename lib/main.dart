import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/storage_service.dart';
import 'models/location.dart';
import 'models/item.dart';
import 'models/book.dart';
import 'models/game.dart';
import 'models/borrow.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.init();
  runApp(LedgerApp(storage: storage));
}

class LedgerApp extends StatelessWidget {
  final StorageService storage;
  const LedgerApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(storage: storage),
      child: MaterialApp(
        title: 'Ledger',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const HomeScreen(),
      ),
    );
  }
}

class AppState extends ChangeNotifier {
  final StorageService _storage;

  List<Location> locations = [];
  List<Item> items = [];
  List<Book> books = [];
  List<Game> games = [];
  Map<String, int> counters = {'box': 0, 'shelf': 0, 'drawer': 0, 'room': 0, 'bin': 0, 'other': 0};

  AppState({required StorageService storage}) : _storage = storage {
    _loadAll();
  }

  Future<void> _loadAll() async {
    locations = await _storage.getLocations();
    items = await _storage.getItems();
    books = await _storage.getBooks();
    games = await _storage.getGames();
    counters = await _storage.getCounters();
    notifyListeners();
  }

  static const _prefixes = {'box': 'BOX', 'shelf': 'SHF', 'drawer': 'DRW', 'room': 'RM', 'bin': 'BIN', 'other': 'OTH'};

  String _genCode(String type) {
    counters[type] = (counters[type] ?? 0) + 1;
    return '${_prefixes[type]}-${(counters[type]!).toString().padLeft(2, '0')}';
  }

  Future<void> addLocation(String type, String name) async {
    final code = _genCode(type);
    locations.add(Location(
      id: DateTime.now().millisecondsSinceEpoch.toString() + (1000 + (DateTime.now().microsecond % 9000)).toString(),
      type: type,
      code: code,
      name: name,
      created: DateTime.now().millisecondsSinceEpoch,
    ));
    await _storage.saveLocations(locations);
    await _storage.saveCounters(counters);
    notifyListeners();
  }

  Future<void> deleteLocation(String id) async {
    locations.removeWhere((l) => l.id == id);
    items.removeWhere((i) => i.locationId == id);
    books.removeWhere((b) => b.locationId == id);
    games.removeWhere((g) => g.locationId == id);
    await _storage.saveLocations(locations);
    await _storage.saveItems(items);
    await _storage.saveBooks(books);
    await _storage.saveGames(games);
    notifyListeners();
  }

  Location? findLocation(String? id) {
    if (id == null) return null;
    try { return locations.firstWhere((l) => l.id == id); } catch (_) { return null; }
  }

  Location? findLocationByCode(String code) {
    final c = code.trim().toLowerCase();
    try { return locations.firstWhere((l) => l.code.toLowerCase() == c); } catch (_) { return null; }
  }

  Future<void> addItem(Item item) async {
    items.add(item);
    await _storage.saveItems(items);
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    items.removeWhere((i) => i.id == id);
    await _storage.saveItems(items);
    notifyListeners();
  }

  Future<void> addBook(Book book) async {
    books.add(book);
    await _storage.saveBooks(books);
    notifyListeners();
  }

  Future<void> deleteBook(String id) async {
    books.removeWhere((b) => b.id == id);
    await _storage.saveBooks(books);
    notifyListeners();
  }

  Future<void> addGame(Game game) async {
    games.add(game);
    await _storage.saveGames(games);
    notifyListeners();
  }

  Future<void> deleteGame(String id) async {
    games.removeWhere((g) => g.id == id);
    await _storage.saveGames(games);
    notifyListeners();
  }

  Future<void> setBorrow(String kind, String id, String borrower, String due) async {
    final lentOn = DateTime.now().toIso8601String().split('T')[0];
    if (kind == 'item') {
      final idx = items.indexWhere((i) => i.id == id);
      if (idx >= 0) { items[idx] = items[idx].copyWith(borrow: Borrow(borrower: borrower, due: due, lentOn: lentOn)); await _storage.saveItems(items); }
    } else if (kind == 'book') {
      final idx = books.indexWhere((b) => b.id == id);
      if (idx >= 0) { books[idx] = books[idx].copyWith(borrow: Borrow(borrower: borrower, due: due, lentOn: lentOn)); await _storage.saveBooks(books); }
    } else if (kind == 'game') {
      final idx = games.indexWhere((g) => g.id == id);
      if (idx >= 0) { games[idx] = games[idx].copyWith(borrow: Borrow(borrower: borrower, due: due, lentOn: lentOn)); await _storage.saveGames(games); }
    }
    notifyListeners();
  }

  Future<void> markReturned(String kind, String id) async {
    if (kind == 'item') {
      final idx = items.indexWhere((i) => i.id == id);
      if (idx >= 0) { items[idx] = items[idx].copyWith(borrow: null); await _storage.saveItems(items); }
    } else if (kind == 'book') {
      final idx = books.indexWhere((b) => b.id == id);
      if (idx >= 0) { books[idx] = books[idx].copyWith(borrow: null); await _storage.saveBooks(books); }
    } else if (kind == 'game') {
      final idx = games.indexWhere((g) => g.id == id);
      if (idx >= 0) { games[idx] = games[idx].copyWith(borrow: null); await _storage.saveGames(games); }
    }
    notifyListeners();
  }

  Future<void> setBorrowedFrom(String kind, String id, String owner, String? dueBack) async {
    final bf = BorrowedFrom(owner: owner, dueBack: dueBack);
    if (kind == 'book') {
      final idx = books.indexWhere((b) => b.id == id);
      if (idx >= 0) { books[idx] = books[idx].copyWith(borrowedFrom: bf); await _storage.saveBooks(books); }
    } else if (kind == 'game') {
      final idx = games.indexWhere((g) => g.id == id);
      if (idx >= 0) { games[idx] = games[idx].copyWith(borrowedFrom: bf); await _storage.saveGames(games); }
    }
    notifyListeners();
  }

  Future<void> clearBorrowedFrom(String kind, String id) async {
    if (kind == 'book') {
      final idx = books.indexWhere((b) => b.id == id);
      if (idx >= 0) { books[idx] = books[idx].copyWith(borrowedFrom: null); await _storage.saveBooks(books); }
    } else if (kind == 'game') {
      final idx = games.indexWhere((g) => g.id == id);
      if (idx >= 0) { games[idx] = games[idx].copyWith(borrowedFrom: null); await _storage.saveGames(games); }
    }
    notifyListeners();
  }

  Future<void> updateGameProgress(String id, {bool? completed, int? hoursPlayed}) async {
    final idx = games.indexWhere((g) => g.id == id);
    if (idx >= 0) {
      final now = DateTime.now().toIso8601String().split('T')[0];
      games[idx] = games[idx].copyWith(
        completed: completed,
        completedDate: completed == true ? now : games[idx].completedDate,
        hoursPlayed: hoursPlayed,
        lastPlayed: now,
      );
      await _storage.saveGames(games);
      notifyListeners();
    }
  }

  Future<void> updateBookProgress(String id, {int? currentPage, int? currentChapter}) async {
    final idx = books.indexWhere((b) => b.id == id);
    if (idx >= 0) {
      books[idx] = books[idx].copyWith(
        currentPage: currentPage,
        currentChapter: currentChapter,
        lastRead: DateTime.now().toIso8601String().split('T')[0],
      );
      await _storage.saveBooks(books);
      notifyListeners();
    }
  }

  Map<String, int> countsForLocation(String id) {
    return {
      'items': items.where((i) => i.locationId == id).length,
      'books': books.where((b) => b.locationId == id).length,
      'games': games.where((g) => g.locationId == id).length,
    };
  }

  List<dynamic> get continueItems {
    final cont = <dynamic>[];
    final recentGames = games.where((g) => g.lastPlayed != null && !g.completed).toList()
      ..sort((a, b) => (b.lastPlayed ?? '').compareTo(a.lastPlayed ?? ''));
    if (recentGames.isNotEmpty) cont.add(recentGames.first);
    final recentBooks = books.where((b) => b.lastRead != null).toList()
      ..sort((a, b) => (b.lastRead ?? '').compareTo(a.lastRead ?? ''));
    if (recentBooks.isNotEmpty) cont.add(recentBooks.first);
    return cont;
  }

  int get totalBooks => books.length;
  int get totalGames => games.length;
  int get totalItems => items.length;
  int get totalLocations => locations.length;
}
