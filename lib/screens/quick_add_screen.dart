import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../services/lookup_service.dart';
import '../models/item.dart';
import '../models/book.dart';
import '../models/game.dart';
import '../widgets/candy_button.dart';
import '../widgets/playful_input.dart';
import '../widgets/playful_card.dart';
import 'scanner_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QuickAddScreen extends StatefulWidget {
  const QuickAddScreen({super.key});

  @override
  State<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends State<QuickAddScreen> {
  String? _quickLocId;
  String _feedback = '';

  final _isbnCtrl = TextEditingController();
  String _isbnType = 'ISBN';
  final _bookTitleCtrl = TextEditingController();
  final _bookAuthorCtrl = TextEditingController();
  String _bookType = 'Book';
  String _bookCover = '';

  final _gameBarcodeCtrl = TextEditingController();
  final _gameTitleCtrl = TextEditingController();
  String _gamePlatform = 'PS4';
  String _gameCover = '';

  final _itemNameCtrl = TextEditingController();
  final _itemCategoryCtrl = TextEditingController();

  void _flash(String msg) {
    setState(() => _feedback = msg);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _feedback == msg) setState(() => _feedback = '');
    });
  }

  Future<void> _scanLocation() async {
    final code = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const ScannerScreen(formats: [BarcodeFormat.qrCode], title: 'Scan Location QR')));
    if (!mounted) return;
    if (code == null) return;
    final loc = context.read<AppState>().findLocationByCode(code);
    if (loc != null) {
      setState(() => _quickLocId = loc.id);
    } else {
      _flash('That code isn\'t in Ledger yet — pick from the dropdown.');
    }
  }

  Future<void> _scanBook() async {
    final code = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const ScannerScreen(formats: [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE], title: 'Scan Barcode')));
    if (code != null) {
      _isbnCtrl.text = code;
      _lookupBook();
    }
  }

  Future<void> _scanGame() async {
    final code = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const ScannerScreen(formats: [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE], title: 'Scan Barcode')));
    if (code != null) {
      _gameBarcodeCtrl.text = code;
      _lookupGame();
    }
  }

  Future<void> _lookupBook() async {
    final info = await LookupService.lookupBook(_isbnCtrl.text.trim(), _isbnType);
    if (info != null && info.title.isNotEmpty) {
      _bookTitleCtrl.text = info.title;
      _bookAuthorCtrl.text = info.author;
      _bookCover = info.cover;
      _flash('Found it — check details below.');
    } else {
      _flash('Couldn\'t find that code online — fill in manually.');
    }
  }

  Future<void> _lookupGame() async {
    final info = await LookupService.lookupUPC(_gameBarcodeCtrl.text.trim());
    if (info != null && info.title.isNotEmpty) {
      _gameTitleCtrl.text = info.title;
      _gameCover = info.cover;
      _flash('Found it — check title below.');
    } else {
      _flash('Couldn\'t find that barcode online — fill in manually.');
    }
  }

  Future<void> _addBook() async {
    if (_quickLocId == null) { _flash('Choose a shelf first.'); return; }
    if (_bookTitleCtrl.text.trim().isEmpty) { _flash('Enter a title.'); return; }
    final book = Book(
      id: DateTime.now().millisecondsSinceEpoch.toString() + (1000 + DateTime.now().microsecond % 9000).toString(),
      isbn: _isbnCtrl.text.trim().isEmpty ? 'manual-${DateTime.now().millisecondsSinceEpoch}' : _isbnCtrl.text.trim(),
      codeType: _isbnType,
      title: _bookTitleCtrl.text.trim(),
      author: _bookAuthorCtrl.text.trim(),
      type: _bookType,
      cover: _bookCover,
      locationId: _quickLocId!,
      borrow: null,
      created: DateTime.now().millisecondsSinceEpoch,
    );
    await context.read<AppState>().addBook(book);
    if (!mounted) return;
    _isbnCtrl.clear(); _bookTitleCtrl.clear(); _bookAuthorCtrl.clear(); _bookCover = '';
    _flash('Added "${book.title}" to ${context.read<AppState>().findLocation(_quickLocId!)?.code}.');
  }

  Future<void> _addGame() async {
    if (_quickLocId == null) { _flash('Choose a shelf first.'); return; }
    if (_gameTitleCtrl.text.trim().isEmpty) { _flash('Enter a title.'); return; }
    final game = Game(
      id: DateTime.now().millisecondsSinceEpoch.toString() + (1000 + DateTime.now().microsecond % 9000).toString(),
      barcode: _gameBarcodeCtrl.text.trim(),
      title: _gameTitleCtrl.text.trim(),
      platform: _gamePlatform,
      cover: _gameCover,
      locationId: _quickLocId!,
      borrow: null,
      created: DateTime.now().millisecondsSinceEpoch,
    );
    await context.read<AppState>().addGame(game);
    _gameBarcodeCtrl.clear(); _gameTitleCtrl.clear(); _gameCover = '';
    _flash('Added "${game.title}" to ${context.read<AppState>().findLocation(_quickLocId!)?.code}.');
  }

  Future<void> _addItem() async {
    if (_quickLocId == null) { _flash('Choose a shelf first.'); return; }
    if (_itemNameCtrl.text.trim().isEmpty) { _flash('Enter a name.'); return; }
    final item = Item(
      id: DateTime.now().millisecondsSinceEpoch.toString() + (1000 + DateTime.now().microsecond % 9000).toString(),
      name: _itemNameCtrl.text.trim(),
      category: _itemCategoryCtrl.text.trim(),
      notes: '',
      locationId: _quickLocId!,
      borrow: null,
      created: DateTime.now().millisecondsSinceEpoch,
    );
    await context.read<AppState>().addItem(item);
    _itemNameCtrl.clear(); _itemCategoryCtrl.clear();
    _flash('Added "${item.name}" to ${context.read<AppState>().findLocation(_quickLocId!)?.code}.');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final locs = state.locations.toList()..sort((a, b) => a.code.compareTo(b.code));
    final currentLoc = state.findLocation(_quickLocId);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('QUICK ADD', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Scan the shelf\'s QR code once, then scan or type as many things as you like.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 20),

          Text('1. CHOOSE THE SHELF', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 13)),
          const SizedBox(height: 10),
          Row(children: [CandyButton(text: 'SCAN LOCATION QR', icon: Icons.qr_code_scanner, isSecondary: true, onPressed: _scanLocation)]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.foreground, width: 2)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _quickLocId,
                hint: Text(locs.isEmpty ? 'No locations yet — add one first' : 'choose…', style: TextStyle(color: AppColors.mutedForeground)),
                items: [
                  if (locs.isEmpty) const DropdownMenuItem(value: '', child: Text('No locations yet')),
                  ...locs.map((l) => DropdownMenuItem(value: l.id, child: Text('${l.code}${l.name.isNotEmpty ? ' · ${l.name}' : ''}', style: Theme.of(context).textTheme.bodyLarge))),
                ],
                onChanged: (v) => setState(() => _quickLocId = v),
              ),
            ),
          ),
          const SizedBox(height: 10),
          PlayfulCard(
            shadowColor: AppColors.tertiary,
            child: Text(currentLoc != null ? 'Adding to: ${currentLoc.code}${currentLoc.name.isNotEmpty ? ' · ${currentLoc.name}' : ''}' : 'No shelf selected yet.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 24),

          if (_feedback.isNotEmpty) ...[
            Text(_feedback, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
          ],

          PlayfulCard(
            shadowColor: AppColors.secondary.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BOOK / MANGA', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 13, color: AppColors.accent)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(flex: 2, child: PlayfulInput(controller: _isbnCtrl, label: 'ISBN / ISSN', hint: 'ISBN / ISSN', keyboardType: TextInputType.number)),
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
                    CandyButton(text: 'LOOK UP', isSecondary: true, onPressed: _lookupBook),
                  ],
                ),
                const SizedBox(height: 8),
                Row(children: [CandyButton(text: 'SCAN BARCODE', icon: Icons.camera_alt, isSecondary: true, onPressed: _scanBook)]),
                const SizedBox(height: 12),
                PlayfulInput(controller: _bookTitleCtrl, label: 'Title', hint: 'title'),
                const SizedBox(height: 8),
                PlayfulInput(controller: _bookAuthorCtrl, label: 'Author', hint: 'author'),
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
                const SizedBox(height: 12),
                CandyButton(text: 'ADD BOOK TO SHELF', onPressed: _addBook),
              ],
            ),
          ),
          const SizedBox(height: 16),

          PlayfulCard(
            shadowColor: AppColors.quaternary.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GAME', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 13, color: AppColors.quaternary)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(flex: 2, child: PlayfulInput(controller: _gameBarcodeCtrl, label: 'Barcode', hint: 'UPC/EAN', keyboardType: TextInputType.number)),
                    const SizedBox(width: 8),
                    CandyButton(text: 'LOOK UP', isSecondary: true, onPressed: _lookupGame),
                  ],
                ),
                const SizedBox(height: 8),
                Row(children: [CandyButton(text: 'SCAN BARCODE', icon: Icons.camera_alt, isSecondary: true, onPressed: _scanGame)]),
                const SizedBox(height: 12),
                PlayfulInput(controller: _gameTitleCtrl, label: 'Title', hint: 'title'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.foreground, width: 2)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _gamePlatform,
                      items: const [DropdownMenuItem(value: 'PS3', child: Text('PS3')), DropdownMenuItem(value: 'PS4', child: Text('PS4')), DropdownMenuItem(value: 'PS5', child: Text('PS5')), DropdownMenuItem(value: 'Other', child: Text('Other'))],
                      onChanged: (v) => setState(() => _gamePlatform = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                CandyButton(text: 'ADD GAME TO SHELF', onPressed: _addGame),
              ],
            ),
          ),
          const SizedBox(height: 16),

          PlayfulCard(
            shadowColor: AppColors.tertiary.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GENERAL ITEM', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 13, color: AppColors.tertiary)),
                const SizedBox(height: 10),
                PlayfulInput(controller: _itemNameCtrl, label: 'Name', hint: 'name'),
                const SizedBox(height: 8),
                PlayfulInput(controller: _itemCategoryCtrl, label: 'Category', hint: 'category (optional)'),
                const SizedBox(height: 12),
                CandyButton(text: 'ADD ITEM TO SHELF', onPressed: _addItem),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
