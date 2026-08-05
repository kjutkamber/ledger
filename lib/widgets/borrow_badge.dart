import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/borrow.dart';

class BorrowBadge extends StatelessWidget {
  final Borrow? borrow;
  final VoidCallback? onLend;
  final VoidCallback? onReturn;

  const BorrowBadge({super.key, this.borrow, this.onLend, this.onReturn});

  @override
  Widget build(BuildContext context) {
    if (borrow == null) {
      return GestureDetector(
        onTap: onLend,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(color: AppColors.foreground, width: 2),
          ),
          child: Text(
            'LEND OUT',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 11),
          ),
        ),
      );
    }

    final now = DateTime.now();
    final due = DateTime.tryParse(borrow!.due);
    final isOverdue = due != null && due.isBefore(DateTime(now.year, now.month, now.day));

    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.brick,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.foreground, width: 1.5),
          ),
          child: Text(
            'BORROWED',
            style: GoogleFonts.ibmPlexMono(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600, letterSpacing: 0.04),
          ),
        ),
        Text(
          'to ${borrow!.borrower}, due ${borrow!.due}${isOverdue ? ' (OVERDUE)' : ''}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isOverdue ? AppColors.brick : AppColors.mutedForeground,
                fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w400,
              ),
        ),
        GestureDetector(
          onTap: onReturn,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(color: AppColors.foreground, width: 2),
            ),
            child: Text(
              'MARK RETURNED',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}
