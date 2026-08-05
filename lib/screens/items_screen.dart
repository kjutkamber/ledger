import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../models/item.dart';
import '../widgets/playful_card.dart';
import '../widgets/playful_input.dart';
import '../widgets/candy_button.dart';
import '../widgets/location_badge.dart';
import '../widgets/borrow_badge.dart';
import 'lend_dialog.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  final _nameCtrl = TextEditingController();
  final _catCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String? _locId;

  Future<void> _submit() async {
    final state = context.read<AppState>();
    if (_locId == null || _locId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a location first under Locations & Labels')));
      return;
    }
    final item = Item(
      id: DateTime.now().millisecondsSinceEpoch.toString() + (1000 + DateTime.now().microsecond % 9000).toString(),
      name: _nameCtrl.text.trim(),
      category: _catCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      locationId: _locId!,
      borrow: null,
      created: DateTime.now().millisecondsSinceEpoch,
    );
    await state.addItem(item);
    _nameCtrl.clear(); _catCtrl.clear(); _notesCtrl.clear();
    setState(() => _locId = null);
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
          Text('LOG AN ITEM', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Assign it to a location code.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          PlayfulInput(controller: _nameCtrl, label: 'Name', hint: 'e.g. soldering iron'),
          const SizedBox(height: 8),
          PlayfulInput(controller: _catCtrl, label: 'Category', hint: 'e.g. tools'),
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
          const SizedBox(height: 8),
          PlayfulInput(controller: _notesCtrl, label: 'Notes', hint: 'anything worth remembering', maxLines: 2),
          const SizedBox(height: 12),
          CandyButton(text: 'ADD ITEM', onPressed: _submit),
          const SizedBox(height: 24),
          Text('ALL ITEMS', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          if (state.items.isEmpty)
            Text('Nothing logged yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else
            ...state.items.reversed.map((i) {
              final loc = state.findLocation(i.locationId);
              return PlayfulCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(i.name, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                              if (i.category.isNotEmpty) Text('· ${i.category}', style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  LocationBadge(code: loc?.code ?? '—'),
                                  if (loc != null && loc.name.isNotEmpty) Text(loc.name, style: Theme.of(context).textTheme.bodySmall),
                                  if (i.notes.isNotEmpty) Text('· ${i.notes}', style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => state.deleteItem(i.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(9999), border: Border.all(color: AppColors.brick, width: 2)),
                            child: Text('DELETE', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.brick, fontSize: 10)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    BorrowBadge(
                      borrow: i.borrow,
                      onLend: () async {
                        final res = await showDialog<Map<String, String>>(context: context, builder: (_) => LendDialog(title: i.name));
                        if (res != null) await state.setBorrow('item', i.id, res['borrower']!, res['due']!);
                      },
                      onReturn: () => state.markReturned('item', i.id),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
