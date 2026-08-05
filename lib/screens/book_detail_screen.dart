import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../models/book.dart';
import '../widgets/playful_card.dart';
import '../widgets/candy_button.dart';
import '../widgets/location_badge.dart';
import '../widgets/borrow_badge.dart';
import 'lend_dialog.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late TextEditingController _pageCtrl;
  late TextEditingController _chapterCtrl;

  @override
  void initState() {
    super.initState();
    _pageCtrl = TextEditingController(text: '${widget.book.currentPage}');
    _chapterCtrl = TextEditingController(text: '${widget.book.currentChapter}');
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _chapterCtrl.dispose();
    super.dispose();
  }

  void _updateProgress(AppState state) {
    final page = int.tryParse(_pageCtrl.text) ?? widget.book.currentPage;
    final chapter = int.tryParse(_chapterCtrl.text) ?? widget.book.currentChapter;
    state.updateBookProgress(widget.book.id, currentPage: page, currentChapter: chapter);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final book = state.books.firstWhere((b) => b.id == widget.book.id, orElse: () => widget.book);
    final loc = state.findLocation(book.locationId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text('BOOK', style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            PlayfulCard(
              shadowColor: AppColors.accent.withValues(alpha: 0.3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (book.cover.isNotEmpty)
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(book.cover, width: 100, height: 150, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                  if (book.cover.isNotEmpty) const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(book.title, style: Theme.of(context).textTheme.displayMedium),
                        if (book.author.isNotEmpty) Text('by ${book.author}', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.mutedForeground)),
                        const SizedBox(height: 8),
                        LocationBadge(code: loc?.code ?? '—'),
                        if (loc != null && loc.name.isNotEmpty) Text(loc.name, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text('${book.codeType} ${book.isbn}', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Progress
            Text('YOUR PROGRESS', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            PlayfulCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PAGE', style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (book.currentPage > 0) {
                                      state.updateBookProgress(book.id, currentPage: book.currentPage - 1, currentChapter: book.currentChapter);
                                      _pageCtrl.text = '${book.currentPage - 1}';
                                    }
                                  },
                                  child: const Icon(Icons.remove_circle_outline, size: 28),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 70,
                                  child: TextField(
                                    controller: _pageCtrl,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 22),
                                    decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                                      border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.foreground, width: 2)),
                                    ),
                                    onSubmitted: (_) => _updateProgress(state),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: () {
                                    state.updateBookProgress(book.id, currentPage: book.currentPage + 1, currentChapter: book.currentChapter);
                                    _pageCtrl.text = '${book.currentPage + 1}';
                                  },
                                  child: const Icon(Icons.add_circle_outline, size: 28),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CHAPTER', style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (book.currentChapter > 0) {
                                      state.updateBookProgress(book.id, currentPage: book.currentPage, currentChapter: book.currentChapter - 1);
                                      _chapterCtrl.text = '${book.currentChapter - 1}';
                                    }
                                  },
                                  child: const Icon(Icons.remove_circle_outline, size: 28),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 70,
                                  child: TextField(
                                    controller: _chapterCtrl,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 22),
                                    decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                                      border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.foreground, width: 2)),
                                    ),
                                    onSubmitted: (_) => _updateProgress(state),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: () {
                                    state.updateBookProgress(book.id, currentPage: book.currentPage, currentChapter: book.currentChapter + 1);
                                    _chapterCtrl.text = '${book.currentChapter + 1}';
                                  },
                                  child: const Icon(Icons.add_circle_outline, size: 28),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (book.lastRead != null)
                    Text('Last read: ${book.lastRead}', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Lend out
            Text('LENDING', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            BorrowBadge(
              borrow: book.borrow,
              onLend: () async {
                final res = await showDialog<Map<String, String>>(context: context, builder: (_) => LendDialog(title: book.title));
                if (res != null) await state.setBorrow('book', book.id, res['borrower']!, res['due']!);
              },
              onReturn: () => state.markReturned('book', book.id),
            ),
            const SizedBox(height: 20),

            // Borrowed from
            Text('BORROWED FROM', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            if (book.borrowedFrom != null)
              PlayfulCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('From: ${book.borrowedFrom!.owner}', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                          if (book.borrowedFrom!.dueBack != null)
                            Text('Due back: ${book.borrowedFrom!.dueBack}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => state.clearBorrowedFrom('book', book.id),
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
                    await state.setBorrowedFrom('book', book.id, owner, null);
                  }
                },
              ),
            const SizedBox(height: 20),

            // Delete
            Center(
              child: CandyButton(
                text: 'DELETE BOOK',
                color: AppColors.brick,
                onPressed: () {
                  state.deleteBook(book.id);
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
