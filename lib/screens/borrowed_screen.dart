import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/playful_card.dart';
import '../widgets/candy_button.dart';
import 'book_detail_screen.dart';
import 'game_detail_screen.dart';

class BorrowedScreen extends StatelessWidget {
  const BorrowedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final now = DateTime.now();

    final lentOut = [
      ...state.items.where((i) => i.borrow != null).map((i) => _Loan(kind: 'Item', id: i.id, title: i.name, due: i.borrow!.due, borrower: i.borrow!.borrower, isLentOut: true)),
      ...state.books.where((b) => b.borrow != null).map((b) => _Loan(kind: 'Book', id: b.id, title: b.title, due: b.borrow!.due, borrower: b.borrow!.borrower, isLentOut: true)),
      ...state.games.where((g) => g.borrow != null).map((g) => _Loan(kind: 'Game', id: g.id, title: g.title, due: g.borrow!.due, borrower: g.borrow!.borrower, isLentOut: true)),
    ];
    lentOut.sort((a, b) => a.due.compareTo(b.due));

    final borrowedFrom = [
      ...state.books.where((b) => b.borrowedFrom != null).map((b) => _Loan(kind: 'Book', id: b.id, title: b.title, due: b.borrowedFrom!.dueBack ?? '', borrower: b.borrowedFrom!.owner, isLentOut: false)),
      ...state.games.where((g) => g.borrowedFrom != null).map((g) => _Loan(kind: 'Game', id: g.id, title: g.title, due: g.borrowedFrom!.dueBack ?? '', borrower: g.borrowedFrom!.owner, isLentOut: false)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('LENT OUT', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Anything currently on loan, soonest due date first.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 10),
          if (lentOut.isEmpty)
            Text('Nothing on loan right now.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else
            ...lentOut.map((x) {
              final due = DateTime.tryParse(x.due);
              final isOverdue = due != null && due.isBefore(DateTime(now.year, now.month, now.day));
              return PlayfulCard(
                shadowColor: isOverdue ? AppColors.brick.withValues(alpha: 0.3) : null,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.foreground, width: 1.5)),
                            child: Text(x.kind.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.05))),
                          const SizedBox(height: 6),
                          Text(x.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                          Text('to ${x.borrower} · due ${x.due}${isOverdue ? ' — OVERDUE' : ''}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: isOverdue ? AppColors.brick : AppColors.mutedForeground, fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w400)),
                        ],
                      ),
                    ),
                    CandyButton(text: 'MARK RETURNED', isSecondary: true, onPressed: () => state.markReturned(x.kind.toLowerCase(), x.id)),
                  ],
                ),
              );
            }),
          const SizedBox(height: 24),
          Text('BORROWED FROM OTHERS', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Things you borrowed from other people.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 10),
          if (borrowedFrom.isEmpty)
            Text('Nothing borrowed right now.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else
            ...borrowedFrom.map((x) {
              return PlayfulCard(
                onTap: () {
                  if (x.kind == 'Book') {
                    final book = state.books.firstWhere((b) => b.id == x.id);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)));
                  } else {
                    final game = state.games.firstWhere((g) => g.id == x.id);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailScreen(game: game)));
                  }
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.tertiary, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.foreground, width: 1.5)),
                            child: Text(x.kind.toUpperCase(), style: const TextStyle(color: AppColors.foreground, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.05))),
                          const SizedBox(height: 6),
                          Text(x.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                          Text('from ${x.borrower}${x.due.isNotEmpty ? ' · return by ${x.due}' : ''}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _Loan {
  final String kind;
  final String id;
  final String title;
  final String due;
  final String borrower;
  final bool isLentOut;
  _Loan({required this.kind, required this.id, required this.title, required this.due, required this.borrower, required this.isLentOut});
}
