import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/candy_button.dart';
import '../widgets/playful_input.dart';

class LendDialog extends StatefulWidget {
  final String title;

  const LendDialog({super.key, required this.title});

  @override
  State<LendDialog> createState() => _LendDialogState();
}

class _LendDialogState extends State<LendDialog> {
  final _nameCtrl = TextEditingController();
  DateTime? _dueDate;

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
            Text('LEND OUT', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(widget.title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            PlayfulInput(
              controller: _nameCtrl,
              label: 'Borrowed by',
              hint: 'Name',
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 14)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(primary: AppColors.accent),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null) setState(() => _dueDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.input,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.foreground, width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _dueDate == null
                          ? 'Choose return date'
                          : 'Due: ${_dueDate!.toIso8601String().split('T')[0]}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: _dueDate == null ? AppColors.mutedForeground : AppColors.foreground,
                          ),
                    ),
                    const Icon(Icons.calendar_today, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: CandyButton(
                    text: 'SAVE',
                    onPressed: () {
                      if (_nameCtrl.text.trim().isNotEmpty && _dueDate != null) {
                        Navigator.pop(context, {
                          'borrower': _nameCtrl.text.trim(),
                          'due': _dueDate!.toIso8601String().split('T')[0],
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CandyButton(
                    text: 'CANCEL',
                    isSecondary: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
