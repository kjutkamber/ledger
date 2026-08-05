import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../services/lookup_service.dart';
import '../models/game.dart';
import '../widgets/playful_input.dart';
import '../widgets/candy_button.dart';
import 'scanner_screen.dart';
import 'game_detail_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  final _barcodeCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  String _platform = 'PS4';
  String _cover = '';
  String? _locId;

  Future<void> _lookup() async {
    final info = await LookupService.lookupUPC(_barcodeCtrl.text.trim());
    if (info != null && info.title.isNotEmpty) {
      setState(() { _titleCtrl.text = info.title; _cover = info.cover; });
    }
  }

  Future<void> _scan() async {
    final code = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const ScannerScreen(formats: [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE], title: 'Scan Barcode')));
    if (code != null) { _barcodeCtrl.text = code; await _lookup(); }
  }

  Future<void> _submit() async {
    final state = context.read<AppState>();
    if (_locId == null || _locId!.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a location first'))); return; }
    final game = Game(
      id: DateTime.now().millisecondsSinceEpoch.toString() + (1000 + DateTime.now().microsecond % 9000).toString(),
      barcode: _barcodeCtrl.text.trim(), title: _titleCtrl.text.trim(), platform: _platform,
      cover: _cover, locationId: _locId!, borrow: null, created: DateTime.now().millisecondsSinceEpoch,
    );
    await state.addGame(game);
    _barcodeCtrl.clear(); _titleCtrl.clear(); _cover = ''; setState(() => _locId = null);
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
          Text('CATALOG A GAME', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(flex: 2, child: PlayfulInput(controller: _barcodeCtrl, label: 'Barcode (UPC/EAN)', hint: 'the barcode number on the case', keyboardType: TextInputType.number)),
            const SizedBox(width: 8),
            CandyButton(text: 'LOOK UP', isSecondary: true, onPressed: _lookup),
          ]),
          const SizedBox(height: 8),
          Row(children: [CandyButton(text: 'SCAN BARCODE', icon: Icons.camera_alt, isSecondary: true, onPressed: _scan)]),
          const SizedBox(height: 8),
          Text('Barcode lookup depends on a free public database and isn\'t always complete.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          PlayfulInput(controller: _titleCtrl, label: 'Title', hint: 'Title'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.foreground, width: 2)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _platform,
                items: const [DropdownMenuItem(value: 'PS3', child: Text('PS3')), DropdownMenuItem(value: 'PS4', child: Text('PS4')), DropdownMenuItem(value: 'PS5', child: Text('PS5')), DropdownMenuItem(value: 'Other', child: Text('Other'))],
                onChanged: (v) => setState(() => _platform = v!),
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
          Text('ALL GAMES', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          if (state.games.isEmpty)
            Text('No games cataloged yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else
            ...state.games.reversed.map((g) {
              final loc = state.findLocation(g.locationId);
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailScreen(game: g))),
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
                      if (g.cover.isNotEmpty)
                        ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(g.cover, width: 50, height: 70, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                      if (g.cover.isNotEmpty) const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(loc != null ? '${loc.code}${loc.name.isNotEmpty ? ' · ${loc.name}' : ''}' : '—', style: Theme.of(context).textTheme.bodySmall),
                            if (g.completed)
                              Text('COMPLETED', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.quaternary, fontWeight: FontWeight.w700)),
                            if (!g.completed && g.hoursPlayed > 0)
                              Text('${g.hoursPlayed}h played', style: Theme.of(context).textTheme.bodySmall),
                            if (g.borrowedFrom != null)
                              Text('Borrowed from ${g.borrowedFrom!.owner}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.tertiary)),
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
