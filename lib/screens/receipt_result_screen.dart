import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/models.dart';
import '../screens/scan_screen.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Layar "Hasil pindai": periksa lalu simpan.
Future<void> openReceiptResult(BuildContext context, ReceiptResult res) {
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptResultScreen(result: res)));
}

class ReceiptResultScreen extends StatefulWidget {
  final ReceiptResult result;
  const ReceiptResultScreen({super.key, required this.result});

  @override
  State<ReceiptResultScreen> createState() => _ReceiptResultScreenState();
}

class _ReceiptResultScreenState extends State<ReceiptResultScreen> {
  late TextEditingController total;
  late TextEditingController store;
  late DateTime date;
  late String categoryName;
  int? walletId;
  bool saved = false;

  @override
  void initState() {
    super.initState();
    final d = widget.result.data;
    total = TextEditingController(text: d.total == null ? '' : ribuan(d.total!));
    store = TextEditingController(text: d.store ?? '');
    date = d.date ?? DateTime.now();
    categoryName = d.category;
    final wallets = context.read<AppState>().wallets;
    if (wallets.isNotEmpty) walletId = wallets.first.id;
  }

  @override
  void dispose() {
    total.dispose();
    store.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => date = picked);
  }

  Future<void> _pickCategory() async {
    final state = context.read<AppState>();
    final cats = state.categories.where((c) => c.type == 'expense').toList();
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.p.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const SheetGrabber(),
            const SizedBox(height: 8),
            for (final c in cats)
              ListTile(
                title: Text(c.name, style: TextStyle(fontWeight: FontWeight.w600, color: ctx.p.ink)),
                trailing: c.name == categoryName ? AppIcon('check', size: 20, color: ctx.p.brand) : null,
                onTap: () => Navigator.of(ctx).pop(c.name),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => categoryName = picked);
  }

  Future<void> _pickWallet() async {
    final state = context.read<AppState>();
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: context.p.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const SheetGrabber(),
            const SizedBox(height: 8),
            for (final w in state.wallets)
              ListTile(
                leading: WalletBadge(logo: w.logo, label: w.name),
                title: Text(w.name, style: TextStyle(fontWeight: FontWeight.w600, color: ctx.p.ink)),
                trailing: walletId == w.id ? AppIcon('check', size: 20, color: ctx.p.brand) : null,
                onTap: () => Navigator.of(ctx).pop(w.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => walletId = picked);
  }

  Future<void> _save() async {
    if (saved) return;
    final state = context.read<AppState>();
    final value = parseRibuan(total.text);
    if (value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Total belum terisi')));
      return;
    }
    final matching = state.categories.where((c) => c.type == 'expense' && c.name == categoryName).toList();
    final expenses = state.categories.where((c) => c.type == 'expense').toList();
    if (expenses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tambahkan kategori pengeluaran dulu')));
      return;
    }
    final cat = matching.isNotEmpty ? matching.first : expenses.last;
    saved = true;
    await state.addTx(Tx(
      type: 'expense',
      amount: value,
      categoryId: cat.id,
      walletId: walletId != null && state.wallets.any((w) => w.id == walletId)
          ? walletId!
          : (state.wallets.isEmpty ? 1 : state.wallets.first.id),
      note: store.text.trim().isEmpty ? null : store.text.trim(),
      date: isoDate(date),
      source: 'scan',
      receiptPath: widget.result.imagePath,
    ));
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi tersimpan')));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(child: AppIcon('chevronLeft', color: p.ink, size: 26)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('Hasil pindai', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.ink)),
                ],
              ),
              const SizedBox(height: 8),
              Text('Periksa dulu sebelum disimpan. Semua isian bisa diubah.',
                  style: TextStyle(fontSize: 13, color: p.mute)),
              const SizedBox(height: 16),
              OutlineCard(
                radius: 18,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
                child: Column(
                  children: [
                    Text('Total pengeluaran', style: TextStyle(fontSize: 13, color: p.mute)),
                    TextField(
                      controller: total,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [RibuanInputFormatter()],
                      style: tabular(TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: p.ink)),
                      decoration: InputDecoration(
                        isDense: true,
                        prefixText: 'Rp',
                        prefixStyle: tabular(TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: p.ink)),
                        hintText: '0',
                        hintStyle: tabular(TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: p.line)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlineCard(
                radius: 18,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _row(p, 'Toko / catatan', TextField(
                      controller: store,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Opsional',
                        hintStyle: TextStyle(fontWeight: FontWeight.w700, color: p.line),
                      ),
                    )),
                    Container(height: 1, color: Palette.sep),
                    _row(p, 'Kategori', GestureDetector(
                      onTap: _pickCategory,
                      child: Text(categoryName,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                    )),
                    Container(height: 1, color: Palette.sep),
                    _row(p, 'Dompet', GestureDetector(
                      onTap: _pickWallet,
                      child: Text(state.wallet(walletId ?? -1)?.name ?? (state.wallets.isEmpty ? '-' : state.wallets.first.name),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                    )),
                    Container(height: 1, color: Palette.sep),
                    _row(p, 'Tanggal', GestureDetector(
                      onTap: _pickDate,
                      child: Text('${date.day} ${bulanTahunPendek(date).split(' ')[0]} ${date.year}',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton('Simpan transaksi', onTap: _save),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: TextButton(
                  onPressed: () async {
                    final res = await Navigator.of(context).push<ReceiptResult>(
                      MaterialPageRoute(builder: (_) => const ScanScreen()),
                    );
                    if (res != null && context.mounted) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => ReceiptResultScreen(result: res)),
                      );
                    }
                  },
                  child: Text('Foto ulang',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.mute)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(Palette p, String label, Widget child) => SizedBox(
        height: 52,
        child: Row(
          children: [
            Text(label, style: TextStyle(fontSize: 13, color: p.mute)),
            const SizedBox(width: 12),
            Expanded(child: Align(alignment: Alignment.centerRight, child: child)),
          ],
        ),
      );
}

/// Formatter "1.125.000" untuk input nominal.
class RibuanInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final n = int.tryParse(digits) ?? 0;
    final s = ribuan(n);
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}
