import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../models/game.dart';
import '../widgets/playful_card.dart';
import '../widgets/candy_button.dart';
import '../screens/scanner_screen.dart';
import '../screens/search_screen.dart';
import '../screens/book_detail_screen.dart';
import '../screens/game_detail_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final cont = state.continueItems;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.input,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.foreground, width: 2),
                boxShadow: const [BoxShadow(color: AppColors.foreground, offset: Offset(4, 4), blurRadius: 0)],
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppColors.mutedForeground),
                  const SizedBox(width: 10),
                  Text('Search items, books, games...', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.mutedForeground)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Scan button
          Row(
            children: [
              Expanded(
                child: CandyButton(
                  text: 'SCAN QR / BARCODE',
                  icon: Icons.qr_code_scanner,
                  onPressed: () async {
                    final code = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(builder: (_) => const ScannerScreen(formats: [BarcodeFormat.qrCode, BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE], title: 'Scan')),
                    );
                    if (code != null && context.mounted) {
                      final loc = state.findLocationByCode(code);
                      if (loc != null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Location: ${loc.code}')));
                      }
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Stats
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Books', count: state.totalBooks, color: AppColors.accent)),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'Games', count: state.totalGames, color: AppColors.quaternary)),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'Items', count: state.totalItems, color: AppColors.tertiary)),
            ],
          ),
          const SizedBox(height: 24),

          // Continue section
          if (cont.isNotEmpty) ...[
            Text('CONTINUE', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            ...cont.map((item) {
              final isGame = item is Game;
              return PlayfulCard(
                onTap: () {
                  if (isGame) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailScreen(game: item)));
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: item)));
                  }
                },
                shadowColor: isGame ? AppColors.quaternary.withValues(alpha: 0.3) : AppColors.accent.withValues(alpha: 0.3),
                child: Row(
                  children: [
                    if (item.cover.isNotEmpty)
                      ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(item.cover, width: 50, height: 70, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                    if (item.cover.isNotEmpty) const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          if (isGame && item.hoursPlayed > 0)
                            Text('${item.hoursPlayed}h played · ${item.completed ? 'Completed' : 'In progress'}', style: Theme.of(context).textTheme.bodySmall),
                          if (!isGame && (item.currentPage > 0 || item.currentChapter > 0))
                            Text('Page ${item.currentPage}${item.currentChapter > 0 ? ' · Ch. ${item.currentChapter}' : ''}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.accent)),
                          Text('Tap to open', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.foreground),
                  ],
                ),
              );
            }),
            const SizedBox(height: 24),
          ],

          // Recently added
          Text('RECENTLY ADDED', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 10),
          if (state.books.isEmpty && state.games.isEmpty)
            Text('Nothing cataloged yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else ...[
            ...state.books.reversed.take(3).map((b) => PlayfulCard(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: b))),
              child: Row(
                children: [
                  if (b.cover.isNotEmpty)
                    ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(b.cover, width: 40, height: 56, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                  if (b.cover.isNotEmpty) const SizedBox(width: 10),
                  Expanded(child: Text(b.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600))),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            )),
            ...state.games.reversed.take(3).map((g) => PlayfulCard(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailScreen(game: g))),
              child: Row(
                children: [
                  if (g.cover.isNotEmpty)
                    ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(g.cover, width: 40, height: 56, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                  if (g.cover.isNotEmpty) const SizedBox(width: 10),
                  Expanded(child: Text(g.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600))),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatCard({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.foreground, width: 2),
      ),
      child: Column(
        children: [
          Text('$count', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28, color: color)),
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
