import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/playful_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final q = _query.trim().toLowerCase();
    final results = <_Result>[];

    if (q.isNotEmpty) {
      for (final i in state.items) {
        final loc = state.findLocation(i.locationId);
        final hay = '${i.name} ${i.category} ${i.notes} ${loc?.code ?? ''} ${loc?.name ?? ''}'.toLowerCase();
        if (hay.contains(q)) {
          results.add(_Result(kind: 'Item', title: i.name, meta: '${loc != null ? '${loc.code}${loc.name.isNotEmpty ? ' · ${loc.name}' : ''}' : '—'}${i.category.isNotEmpty ? ' · ${i.category}' : ''}'));
        }
      }
      for (final b in state.books) {
        final loc = state.findLocation(b.locationId);
        final hay = '${b.title} ${b.author} ${b.isbn} ${loc?.code ?? ''} ${loc?.name ?? ''}'.toLowerCase();
        if (hay.contains(q)) {
          results.add(_Result(kind: b.type, title: '${b.title}${b.author.isNotEmpty ? ' — ${b.author}' : ''}', meta: '${loc != null ? '${loc.code}${loc.name.isNotEmpty ? ' · ${loc.name}' : ''}' : '—'} · ${b.codeType} ${b.isbn}'));
        }
      }
      for (final g in state.games) {
        final loc = state.findLocation(g.locationId);
        final hay = '${g.title} ${g.platform} ${g.barcode} ${loc?.code ?? ''} ${loc?.name ?? ''}'.toLowerCase();
        if (hay.contains(q)) {
          results.add(_Result(kind: 'Game', title: '${g.title} (${g.platform})', meta: loc != null ? '${loc.code}${loc.name.isNotEmpty ? ' · ${loc.name}' : ''}' : '—'));
        }
      }
      for (final l in state.locations) {
        final hay = '${l.code} ${l.name} ${l.type}'.toLowerCase();
        if (hay.contains(q)) {
          final c = state.countsForLocation(l.id);
          results.add(_Result(kind: 'Location', title: '${l.code}${l.name.isNotEmpty ? ' · ${l.name}' : ''}', meta: '${l.type} · ${c['items']} items, ${c['books']} books, ${c['games']} games'));
        }
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FIND ANYTHING', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            onChanged: (v) => setState(() => _query = v),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 18),
            decoration: InputDecoration(
              hintText: 'Search items, books, games, or location codes…',
              filled: true,
              fillColor: AppColors.input,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.foreground, width: 2)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.foreground, width: 2)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.accent, width: 2)),
            ),
          ),
          const SizedBox(height: 16),
          if (q.isEmpty)
            Text('Type to search across everything you\'ve logged.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else if (results.isEmpty)
            Text('Nothing matches yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else
            ...results.map((r) => PlayfulCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.foreground, width: 1.5)),
                    child: Text(r.kind.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.05)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                        Text(r.meta, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            )),
        ],
      ),
    );
  }
}

class _Result {
  final String kind;
  final String title;
  final String meta;
  _Result({required this.kind, required this.title, required this.meta});
}
