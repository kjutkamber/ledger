import 'dart:convert';
import 'package:http/http.dart' as http;

class LookupResult {
  final String title;
  final String author;
  final String cover;

  LookupResult({required this.title, required this.author, required this.cover});
}

class LookupService {
  static Future<LookupResult?> lookupBook(String rawCode, String codeType) async {
    final code = rawCode.replaceAll(RegExp(r'[^0-9Xx]'), '');
    if (code.isEmpty) return null;
    final field = codeType == 'ISSN' ? 'issn' : 'isbn';

    try {
      final res = await http.get(Uri.parse('https://www.googleapis.com/books/v1/volumes?q=$field:$code'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['items'] != null && (data['items'] as List).isNotEmpty) {
          final info = data['items'][0]['volumeInfo'] ?? {};
          final authors = info['authors'] as List? ?? [];
          final images = info['imageLinks'];
          return LookupResult(
            title: info['title'] ?? '',
            author: authors.join(', '),
            cover: images != null ? (images['thumbnail'] ?? images['smallThumbnail'] ?? '') : '',
          );
        }
      }
    } catch (_) {}

    if (field == 'isbn') {
      try {
        final res2 = await http.get(Uri.parse('https://openlibrary.org/api/books?bibkeys=ISBN:$code&format=json&jscmd=data'));
        if (res2.statusCode == 200) {
          final data2 = jsonDecode(res2.body);
          final key = 'ISBN:$code';
          if (data2[key] != null) {
            final b = data2[key];
            final authors = b['authors'] as List? ?? [];
            final coverData = b['cover'];
            return LookupResult(
              title: b['title'] ?? '',
              author: authors.map((a) => a['name']).join(', '),
              cover: coverData != null ? (coverData['medium'] ?? coverData['small'] ?? '') : '',
            );
          }
        }
      } catch (_) {}
    }
    return null;
  }

  static Future<LookupResult?> lookupUPC(String code) async {
    final clean = code.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.isEmpty) return null;
    try {
      final res = await http.get(Uri.parse('https://api.upcitemdb.com/prod/trial/lookup?upc=$clean'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['items'] != null && (data['items'] as List).isNotEmpty) {
          final it = data['items'][0];
          final images = it['images'] as List? ?? [];
          return LookupResult(
            title: it['title'] ?? '',
            author: '',
            cover: images.isNotEmpty ? images[0] : '',
          );
        }
      }
    } catch (_) {}
    return null;
  }
}
