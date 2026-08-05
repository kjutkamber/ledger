import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../services/lookup_service.dart';
import '../models/book.dart';
import '../widgets/playful_input.dart';
import '../widgets/candy_button.dart';
import 'scanner_screen.dart';
import 'book_detail_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _isbnCtrl = TextEditingController();
  String _isbnType = 'ISBN';
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  String _bookType = 'Book';
  String _cover = '';
  String? _locId;

  Future<void> _lookup() async {
    final info = await LookupService.lookupBook(_isbnCtrl.text.trim(), _isbnType);
    if (info != null && info.title.isNotEmpty) {
      setState(() { _titleCtrl.text = info.title; _authorCtrl.text = info.author; _cover = info.cover; });
    }
  }

  Future<void> _scan() async {
    final code = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const ScannerScreen(formats: [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE], title: 'Scan Barcode')));
    if (code != null) { _isbnCtrl.text = code; await _lookup(); }
  }

  Future<void> _submit() async {
    final state = context.read<AppState>();
    if (_locId == null || _locId!.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a location first'))); return; }
    final book = Book(
      id: DateTime.now().millisecondsSinceEpoch.toString() + (1000 + DateTime.now().microsecond % 9000).toString(),
      isbn: _isbnCtrl.text.trim().isEmpty ? 'manual-${DateTime.now().millisecondsSinceEpoch}' : _isbnCtrl.text.trim(),
      codeType: _isbnType, title: _titleCtrl.text.trim(), author: _authorCtrl.text.trim(),
      type: _bookType, cover: _cover, locationId: _locId!, borrow: null, created: DateTime.now().millisecondsSinceEpoch,
    );
    await state.addBook(book);
    _isbnCtrl.clear(); _titleCtrl.clear(); _authorCtrl.clear(); _cover = ''; setState(() => _locId = null);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final locs = state.locations.toList()..sort((a, b) => a.code.compareTo(b.code));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CATALOG A BOOK', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(flex: 2, child: PlayfulInput(controller: _isbnCtrl, label: 'ISBN / ISSN', hint: 'e.g. 9780143127550', keyboardType: TextInputType.number)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.foreground, width: 2)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _isbnType,
                  items: const [DropdownMenuItem(value: 'ISBN', child: Text('ISBN')), DropdownMenuItem(value: 'ISSN', child: Text('ISSN'))],
                  onChanged: (v) => setState(() => _isbnType = v!),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CandyButton(text: 'LOOK UP', isSecondary: true, onPressed: _lookup),
          ]),
          const SizedBox(height: 8),
          Row(children: [CandyButton(text: 'SCAN BARCODE', icon: Icons.camera_alt, isSecondary: true, onPressed: _scan)]),
          const SizedBox(height: 16),
          PlayfulInput(controller: _titleCtrl, label: 'Title', hint: 'Title'),
          const SizedBox(height: 8),
          PlayfulInput(controller: _authorCtrl, label: 'Author', hint: 'Author'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.foreground, width: 2)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _bookType,
                items: const [DropdownMenuItem(value: 'Book', child: Text('Book')), DropdownMenuItem(value: 'Manga', child: Text('Manga'))],
                onChanged: (v) => setState(() => _bookType = v!),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.foreground, width: 2)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _locId,
                hint: Text(locs.isEmpty ? 'No locations yet' : 'choose…', style: TextStyle(color: AppColors.mutedForeground)),
                items: [
                  if (locs.isEmpty) const DropdownMenuItem(value: '', child: Text('No locations yet')),
                  ...locs.map((l) => DropdownMenuItem(value: l.id, child: Text('${l.code}${l.name.isNotEmpty ? ' · ${l.name}' : ''}', style: Theme.of(context).textTheme.bodyLarge))),
                ],
                onChanged: (v) => setState(() => _locId = v),
              ),
            ),
          ),
          const SizedBox(height: 12),
          CandyButton(text: 'ADD TO CATALOG', onPressed: _submit),
          const SizedBox(height: 24),
          Text('ALL BOOKS & MANGA', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          if (state.books.isEmpty)
            Text('No books cataloged yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else
            ...state.books.reversed.map((b) {
              final loc = state.findLocation(b.locationId);
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: b))),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.foreground, width: 2),
                  ),
                  child: Row(
                    children: [
                      if (b.cover.isNotEmpty)
                        ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(b.cover, width: 50, height: 70, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                      if (b.cover.isNotEmpty) const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                            if (b.author.isNotEmpty) Text('by ${b.author}', style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(loc != null ? '${loc.code}${loc.name.isNotEmpty ? ' · ${loc.name}' : ''}' : '—', style: Theme.of(context).textTheme.bodySmall),
                            if (b.currentPage > 0 || b.currentChapter > 0)
                              Text('Page ${b.currentPage}${b.currentChapter > 0 ? ' · Ch. ${b.currentChapter}' : ''}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.accent, fontWeight: FontWeight.w600)),
                            if (b.borrowedFrom != null)
                              Text('Borrowed from ${b.borrowedFrom!.owner}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.tertiary)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
