import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/models.dart';
import '../screens/scan_screen.dart';
import '../screens/receipt_result_screen.dart';
import '../theme/icons.dart';
import '../utils/format.dart';
import 'common.dart';

/// Bottom sheet Tambah / Edit transaksi — sesuai layar "Tambah transaksi".
Future<void> openAddSheet(BuildContext context, {Tx? edit}) {
  return showAppSheet<void>(context, AddSheet(edit: edit));
}

class AddSheet extends StatefulWidget {
  final Tx? edit;
  const AddSheet({super.key, this.edit});

  @override
  State<AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<AddSheet> {
  late String type;
  String amount = '';
  int? catId;
  int? walletId;
  late DateTime date;
  late TextEditingController note;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    type = e?.type ?? 'expense';
    amount = e == null ? '' : '${e.amount}';
    catId = e?.categoryId;
    walletId = e?.walletId;
    date = e == null ? DateTime.now() : parseIsoDate(e.date);
    note = TextEditingController(text: e?.note ?? '');
    final wallets = context.read<AppState>().wallets;
    if (walletId == null && wallets.isNotEmpty) walletId = wallets.first.id;
  }

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  void _press(String v) {
    HapticFeedback.selectionClick();
    setState(() {
      if (v == 'del') {
        amount = amount.isEmpty ? '' : amount.substring(0, amount.length - 1);
      } else {
        final next = (amount + v).replaceFirst(RegExp(r'^0+'), '');
        if (next.length <= 9) amount = next;
      }
    });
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

  Future<void> _save() async {
    final state = context.read<AppState>();
    final value = int.tryParse(amount) ?? 0;
    if (value <= 0 || saving) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi nominal dulu')));
      return;
    }
    final cats = state.categories.where((c) => c.type == type).toList();
    if (cats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tambahkan kategori dulu')));
      return;
    }
    final cid = catId != null && cats.any((c) => c.id == catId) ? catId! : cats.last.id;
    final wid = walletId != null && state.wallets.any((w) => w.id == walletId)
        ? walletId!
        : (state.wallets.isEmpty ? 1 : state.wallets.first.id);
    setState(() => saving = true);
    final t = Tx(
      id: widget.edit?.id,
      type: type,
      amount: value,
      categoryId: cid,
      walletId: wid,
      note: note.text.trim().isEmpty ? null : note.text.trim(),
      date: isoDate(date),
      source: widget.edit?.source ?? 'manual',
      receiptPath: widget.edit?.receiptPath,
    );
    if (widget.edit == null) {
      await state.addTx(t);
    } else {
      await state.updateTx(t);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final state = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus transaksi?', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.ink)),
        content: Text('Tindakan ini tidak bisa dibatalkan.', style: TextStyle(color: ctx.p.mute)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal', style: TextStyle(fontWeight: FontWeight.w700, color: ctx.p.mute)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Hapus', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.cOut)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await state.deleteTx(widget.edit!.id!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final cats = state.categories.where((c) => c.type == type).toList();
    final out = type == 'expense';
    final shown = (amount.isEmpty ? '0' : ribuan(int.parse(amount)));
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '000', '0', 'del'];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetGrabber(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(widget.edit == null ? 'Tambah transaksi' : 'Edit transaksi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
                    const Spacer(),
                    if (widget.edit == null)
                      GestureDetector(
                        onTap: () async {
                          final res = await Navigator.of(context).push<ReceiptResult>(
                            MaterialPageRoute(builder: (_) => const ScanScreen()),
                          );
                          if (res == null || !context.mounted) return;
                          Navigator.of(context).pop();
                          await openReceiptResult(context, res);
                        },
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.brand, width: 2),
                          ),
                          child: Row(
                            children: [
                              AppIcon('camera', color: p.ink, size: 18),
                              const SizedBox(width: 6),
                              Text('Pindai',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(child: AppIcon('close', color: p.mute, size: 22)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      _segment('Pengeluaran', out, () {
                        setState(() {
                          type = 'expense';
                          catId = null;
                        });
                      }),
                      _segment('Pemasukan', !out, () {
                        setState(() {
                          type = 'income';
                          catId = null;
                        });
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Rp$shown',
                    style: tabular(TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: out ? p.cOut : p.cIn,
                    ))),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Dompet', style: TextStyle(fontSize: 12, color: p.mute)),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final w in state.wallets)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: WalletChip(
                            wallet: w,
                            selected: walletId == w.id,
                            onTap: () => setState(() => walletId = w.id),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (context, cons) {
                  const gap = 8.0;
                  final cols = cats.length <= 4 ? cats.length.clamp(1, 4) : 4;
                  final w = (cons.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: 8,
                    children: [
                      for (final c in cats)
                        SizedBox(
                          width: w,
                          height: 48,
                          child: _catButton(c, catId == null ? c.id == cats.last.id : catId == c.id),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 130,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tanggal', style: TextStyle(fontSize: 12, color: p.mute)),
                          const SizedBox(height: 4),
                          _field(
                            child: GestureDetector(
                              onTap: _pickDate,
                              child: Container(
                                height: 44,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  border: Border.all(color: p.line),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(labelTanggalForm(date),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Catatan (opsional)', style: TextStyle(fontSize: 12, color: p.mute)),
                          const SizedBox(height: 4),
                          _field(
                            child: TextField(
                              controller: note,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: p.ink),
                              decoration: InputDecoration(
                                hintText: 'mis. makan siang',
                                hintStyle: TextStyle(color: p.mute),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: p.line),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: p.brand, width: 1.5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 2.2,
                  children: [
                    for (final k in keys)
                      Material(
                        color: p.bg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: p.brand, width: 2),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _press(k),
                          child: Center(
                            child: k == 'del'
                                ? AppIcon('close', color: p.ink, size: 22)
                                : Text(k,
                                    style: tabular(TextStyle(
                                        fontSize: 22, fontWeight: FontWeight.w700, color: p.ink))),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (widget.edit == null)
                  PrimaryButton('Simpan', onTap: _save, bordered: false)
                else
                  Row(
                    children: [
                      Expanded(child: _dangerButton('Hapus', _delete)),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: PrimaryButton('Simpan', onTap: _save, bordered: false),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dangerButton(String label, VoidCallback onTap) {
    final p = context.p;
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.cOut, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 54,
          child: Center(
            child: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: p.cOut)),
          ),
        ),
      ),
    );
  }

  Widget _field({required Widget child}) => child;

  Widget _segment(String label, bool active, VoidCallback onTap) {
    final p = context.p;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? p.card : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: active
                    ? (label == 'Pengeluaran' ? p.cOut : p.cIn)
                    : p.mute,
              )),
        ),
      ),
    );
  }

  Widget _catButton(Category c, bool active) {
    final p = context.p;
    return GestureDetector(
      onTap: () => setState(() => catId = c.id),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: active ? p.brand : Colors.transparent, width: 2),
        ),
        child: Text(c.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.ink)),
      ),
    );
  }
}
