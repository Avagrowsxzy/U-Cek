import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/database.dart';
import '../models/models.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/add_sheet.dart';
import '../widgets/common.dart';

/// Layar "Riwayat": cari, filter bulan/jenis/kategori, ketuk edit, geser hapus.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final search = TextEditingController();
  String type = 'all';
  int? categoryId;
  bool allMonths = false;
  late DateTime month;
  final Set<int> open = {};
  double _dragDx = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    month = DateTime(now.year, now.month);
    search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    final picked = await showModalBottomSheet<DateTime?>(
      context: context,
      backgroundColor: context.p.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetGrabber(),
              const SizedBox(height: 12),
              for (var i = 0; i < 12; i++)
                Builder(builder: (c) {
                  final d = DateTime(now.year, now.month - i);
                  final active = !allMonths && d.year == month.year && d.month == month.month;
                  return ListTile(
                    dense: true,
                    title: Text(bulanTahun(d),
                        style: TextStyle(
                            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                            color: active ? c.p.brand : c.p.ink)),
                    trailing: active ? AppIcon('check', size: 20, color: c.p.brand) : null,
                    onTap: () => Navigator.of(ctx).pop(d),
                  );
                }),
              ListTile(
                dense: true,
                title: Text('Semua bulan',
                    style: TextStyle(
                        fontWeight: allMonths ? FontWeight.w800 : FontWeight.w600,
                        color: allMonths ? ctx.p.brand : ctx.p.ink)),
                onTap: () => Navigator.of(ctx).pop(DateTime(0)),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        if (picked.year == 0) {
          allMonths = true;
        } else {
          allMonths = false;
          month = DateTime(picked.year, picked.month);
        }
      });
    }
  }

  Future<void> _pickCategory() async {
    final state = context.read<AppState>();
    final cats = state.categories;
    final picked = await showModalBottomSheet<int?>(
      context: context,
      backgroundColor: context.p.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetGrabber(),
              const SizedBox(height: 12),
              ListTile(
                dense: true,
                title: Text('Semua kategori',
                    style: TextStyle(
                        fontWeight: categoryId == null ? FontWeight.w800 : FontWeight.w600, color: ctx.p.ink)),
                onTap: () => Navigator.of(ctx).pop(-1),
              ),
              for (final c in cats)
                ListTile(
                  dense: true,
                  leading: CategoryBadge(icon: c.icon, size: 28, iconSize: 18, radius: 10),
                  title: Text('${c.name} (${c.type == 'income' ? 'Masuk' : 'Keluar'})',
                      style: TextStyle(
                          fontWeight: categoryId == c.id ? FontWeight.w800 : FontWeight.w600, color: ctx.p.ink)),
                  onTap: () => Navigator.of(ctx).pop(c.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => categoryId = picked == -1 ? null : picked);
  }

  Future<void> _confirmDelete(BuildContext context, Tx t, AppState state) async {
    HapticFeedback.mediumImpact();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus transaksi?', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.ink)),
        content: Text(
          '${t.note?.isNotEmpty == true ? t.note : state.categoryName(t.categoryId)} · ${signedAmount(t.type, t.amount)}',
          style: TextStyle(color: ctx.p.mute),
        ),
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
    if (ok == true) {
      await state.deleteTx(t.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Transaksi dihapus'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => state.addTx(t),
          ),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final filtered = Summary.filter(
      state.txs,
      year: allMonths ? null : month.year,
      month: allMonths ? null : month.month,
      type: type == 'all' ? null : type,
      categoryId: categoryId,
      query: search.text,
    );
    final groups = Summary.groupByDate(filtered);
    final catName = categoryId == null ? 'Semua kategori' : (state.category(categoryId!)?.name ?? 'Semua kategori');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(title: 'Riwayat', message: 'Semua catatanmu aku simpan.'),
              const SizedBox(height: 14),
              _searchField(p),              const SizedBox(height: 10),
              Row(
                children: [
                  _filterButton(p, allMonths ? 'Semua bulan ▾' : '${bulanTahun(month)} ▾', _pickMonth),
                  const SizedBox(width: 8),
                  Flexible(child: _filterButton(p, '$catName ▾', _pickCategory, maxWidth: 160)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _chip('Semua', 'all'),
                  const SizedBox(width: 8),
                  _chip('Pengeluaran', 'expense'),
                  const SizedBox(width: 8),
                  _chip('Pemasukan', 'income'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? Center(
                  child: Text('Tidak ada transaksi',
                      style: TextStyle(fontSize: 13, color: p.mute)),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                  children: [
                    for (final g in groups) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, top: 4),
                        child: Text(labelGrup(parseIsoDate(g.date)),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.mute)),
                      ),
                      OutlineCard(
                        radius: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          children: [
                            for (var i = 0; i < g.rows.length; i++) ...[
                              if (i > 0) Container(height: 1, color: Palette.sep),
                              _swipeRow(context, p, state, g.rows[i]),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _searchField(Palette p) {
    return Container(
      height: 44,
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14)),
      child: TextField(
        controller: search,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.ink),
        decoration: InputDecoration(
          hintText: 'Cari catatan atau nominal',
          hintStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.mute),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 6),
            child: AppIcon('search', size: 18, color: p.mute),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.brand, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _filterButton(Palette p, String label, VoidCallback onTap, {double? maxWidth}) {
    return Material(
      color: p.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          constraints: BoxConstraints(maxWidth: maxWidth ?? double.infinity),
          alignment: Alignment.center,
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
        ),
      ),
    );
  }

  Widget _chip(String label, String id) {
    final p = context.p;
    final on = type == id;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => type = id),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? p.brand : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: on ? p.brand : p.line),
          ),
          child: Text(label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: on ? p.onbrand : p.ink,
              )),
        ),
      ),
    );
  }

  Widget _swipeRow(BuildContext context, Palette p, AppState state, Tx t) {
    final cat = state.category(t.categoryId);
    final inc = t.type == 'income';
    final isOpen = open.contains(t.id);
    final title = t.note?.isNotEmpty == true ? t.note! : (cat?.name ?? 'Lainnya');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (isOpen) {
          setState(() => open.remove(t.id));
        } else {
          openAddSheet(context, edit: t);
        }
      },
      onHorizontalDragStart: (_) => _dragDx = 0,
      onHorizontalDragUpdate: (d) => _dragDx += d.delta.dx,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -150 || _dragDx < -40) {
          HapticFeedback.lightImpact();
          setState(() => open.add(t.id!));
        } else if (v > 150 || _dragDx > 40) {
          setState(() => open.remove(t.id));
        }
        _dragDx = 0;
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    CategoryBadge(
                      icon: cat?.icon ?? 'other',
                      size: 36,
                      iconSize: 24,
                      radius: 12,
                      outlined: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
                          Text(cat?.name ?? 'Lainnya', style: TextStyle(fontSize: 12, color: p.mute)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(signedAmount(t.type, t.amount),
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: inc ? p.cIn : p.ink)),
                  ],
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: isOpen ? 76 : 0,
              height: 58,
              color: const Color(0xFFA83C17),
              child: isOpen
                  ? GestureDetector(
                      onTap: () => _confirmDelete(context, t, state),
                      child: const Center(
                        child: Text('Hapus',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
