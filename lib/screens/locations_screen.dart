import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/playful_card.dart';
import '../widgets/playful_input.dart';
import '../widgets/candy_button.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  String _locType = 'shelf';
  final _nameCtrl = TextEditingController();
  final Set<String> _selected = {};

  Future<void> _generate() async {
    await context.read<AppState>().addLocation(_locType, _nameCtrl.text.trim());
    _nameCtrl.clear();
  }

  Future<void> _printLabels(List<dynamic> locs) async {
    if (locs.isEmpty) return;
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.GridView(
            crossAxisCount: 2,
            childAspectRatio: 2.2,
            children: locs.map((l) {
              return pw.Container(
                margin: const pw.EdgeInsets.all(8),
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(width: 2),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  children: [
                    pw.Container(
                      width: 80,
                      height: 80,
                      child: pw.BarcodeWidget(
                        barcode: pw.Barcode.qrCode(),
                        data: l.code,
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text(l.type.toUpperCase(), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                          pw.Text(l.code, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                          if (l.name.isNotEmpty) pw.Text(l.name, style: pw.TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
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
          Text('CREATE A LOCATION CODE', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Every box, shelf, drawer, or room gets a short code and a small QR code. Print and stick it on.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.foreground, width: 2)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _locType,
                      items: const [
                        DropdownMenuItem(value: 'box', child: Text('Box')),
                        DropdownMenuItem(value: 'shelf', child: Text('Shelf')),
                        DropdownMenuItem(value: 'drawer', child: Text('Drawer')),
                        DropdownMenuItem(value: 'room', child: Text('Room')),
                        DropdownMenuItem(value: 'bin', child: Text('Bin')),
                        DropdownMenuItem(value: 'other', child: Text('Other')),
                      ],
                      onChanged: (v) => setState(() => _locType = v!),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: PlayfulInput(controller: _nameCtrl, label: 'Label (optional)', hint: 'e.g. winter clothes')),
            ],
          ),
          const SizedBox(height: 12),
          CandyButton(text: 'GENERATE CODE', onPressed: _generate),
          const SizedBox(height: 24),
          Text('ALL LOCATIONS', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          if (locs.isEmpty)
            Text('No locations yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))
          else
            ...locs.map((l) {
              final c = state.countsForLocation(l.id);
              final isSelected = _selected.contains(l.id);
              return PlayfulCard(
                onTap: () => setState(() => isSelected ? _selected.remove(l.id) : _selected.add(l.id)),
                shadowColor: isSelected ? AppColors.accent : null,
                child: Row(
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (v) => setState(() => v! ? _selected.add(l.id) : _selected.remove(l.id)),
                      activeColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.foreground, width: 2),
                    ),
                    QrImageView(data: l.code, size: 60, backgroundColor: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.foreground, width: 1.5)),
                                child: Text(l.code, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 8),
                              if (l.name.isNotEmpty) Expanded(child: Text(l.name, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('${l.type} · ${c['items']} items, ${c['books']} books, ${c['games']} games', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () => _printLabels([l]),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(9999), border: Border.all(color: AppColors.foreground, width: 2)),
                            child: Text('PRINT', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 10)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => state.deleteLocation(l.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(9999), border: Border.all(color: AppColors.brick, width: 2)),
                            child: Text('DELETE', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.brick, fontSize: 10)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: CandyButton(text: 'PRINT SELECTED', isSecondary: true, onPressed: () => _printLabels(locs.where((l) => _selected.contains(l.id)).toList()))),
              const SizedBox(width: 10),
              Expanded(child: CandyButton(text: 'PRINT ALL', isSecondary: true, onPressed: () => _printLabels(locs))),
            ],
          ),
        ],
      ),
    );
  }
}
