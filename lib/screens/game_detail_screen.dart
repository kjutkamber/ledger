import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../models/game.dart';
import '../widgets/playful_card.dart';
import '../widgets/candy_button.dart';
import '../widgets/location_badge.dart';
import '../widgets/borrow_badge.dart';
import 'lend_dialog.dart';

class GameDetailScreen extends StatefulWidget {
  final Game game;
  const GameDetailScreen({super.key, required this.game});

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late TextEditingController _hoursCtrl;

  @override
  void initState() {
    super.initState();
    _hoursCtrl = TextEditingController(text: '${widget.game.hoursPlayed}');
  }

  @override
  void dispose() {
    _hoursCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final game = state.games.firstWhere((g) => g.id == widget.game.id, orElse: () => widget.game);
    final loc = state.findLocation(game.locationId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text('GAME', style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlayfulCard(
              shadowColor: AppColors.quaternary.withValues(alpha: 0.3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (game.cover.isNotEmpty)
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(game.cover, width: 100, height: 150, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                  if (game.cover.isNotEmpty) const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(game.title, style: Theme.of(context).textTheme.displayMedium),
                        const SizedBox(height: 8),
                        LocationBadge(code: loc?.code ?? '—', color: AppColors.mutedForeground),
                        if (loc != null && loc.name.isNotEmpty) Text(loc.name, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(game.platform, style: Theme.of(context).textTheme.bodySmall),
                        if (game.barcode.isNotEmpty) Text(game.barcode, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Completion toggle
            PlayfulCard(
              shadowColor: game.completed ? AppColors.quaternary.withValues(alpha: 0.3) : null,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('STATUS', style: Theme.of(context).textTheme.labelLarge),
                        const SizedBox(height: 6),
                        Text(
                          game.completed ? 'COMPLETED${game.completedDate != null ? ' on ${game.completedDate}' : ''}' : 'IN PROGRESS',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: game.completed ? AppColors.quaternary : AppColors.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CandyButton(
                    text: game.completed ? 'REPLAY' : 'MARK COMPLETE',
                    color: game.completed ? null : AppColors.quaternary,
                    onPressed: () => state.updateGameProgress(game.id, completed: !game.completed, hoursPlayed: game.hoursPlayed),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Hours
            Text('HOURS PLAYED', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            PlayfulCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (game.hoursPlayed > 0) {
                        state.updateGameProgress(game.id, hoursPlayed: game.hoursPlayed - 1);
                        _hoursCtrl.text = '${game.hoursPlayed - 1}';
                      }
                    },
                    child: const Icon(Icons.remove_circle_outline, size: 32),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: _hoursCtrl,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.foreground, width: 2)),
                      ),
                      onSubmitted: (v) {
                        final h = int.tryParse(v) ?? game.hoursPlayed;
                        state.updateGameProgress(game.id, hoursPlayed: h);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () {
                      state.updateGameProgress(game.id, hoursPlayed: game.hoursPlayed + 1);
                      _hoursCtrl.text = '${game.hoursPlayed + 1}';
                    },
                    child: const Icon(Icons.add_circle_outline, size: 32),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Lending
            Text('LENDING', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            BorrowBadge(
              borrow: game.borrow,
              onLend: () async {
                final res = await showDialog<Map<String, String>>(context: context, builder: (_) => LendDialog(title: game.title));
                if (res != null) await state.setBorrow('game', game.id, res['borrower']!, res['due']!);
              },
              onReturn: () => state.markReturned('game', game.id),
            ),
            const SizedBox(height: 20),

            // Borrowed from
            Text('BORROWED FROM', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            if (game.borrowedFrom != null)
              PlayfulCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('From: ${game.borrowedFrom!.owner}', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                          if (game.borrowedFrom!.dueBack != null)
                            Text('Due back: ${game.borrowedFrom!.dueBack}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => state.clearBorrowedFrom('game', game.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(9999), border: Border.all(color: AppColors.brick, width: 2)),
                        child: Text('CLEAR', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.brick, fontSize: 10)),
                      ),
                    ),
                  ],
                ),
              )
            else
              CandyButton(
                text: 'MARK AS BORROWED',
                isSecondary: true,
                onPressed: () async {
                  final owner = await showDialog<String>(context: context, builder: (_) => _BorrowedFromDialog());
                  if (owner != null && owner.isNotEmpty) {
                    await state.setBorrowedFrom('game', game.id, owner, null);
                  }
                },
              ),
            const SizedBox(height: 20),

            Center(
              child: CandyButton(
                text: 'DELETE GAME',
                color: AppColors.brick,
                onPressed: () {
                  state.deleteGame(game.id);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BorrowedFromDialog extends StatefulWidget {
  @override
  State<_BorrowedFromDialog> createState() => _BorrowedFromDialogState();
}

class _BorrowedFromDialogState extends State<_BorrowedFromDialog> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.foreground, width: 2)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('BORROWED FROM', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                hintText: 'Who did you borrow this from?',
                filled: true,
                fillColor: AppColors.input,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.foreground, width: 2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: CandyButton(text: 'SAVE', onPressed: () => Navigator.pop(context, _ctrl.text.trim()))),
                const SizedBox(width: 10),
                Expanded(child: CandyButton(text: 'CANCEL', isSecondary: true, onPressed: () => Navigator.pop(context))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
