import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/models.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/widget_preview_screen.dart';
import 'receipt_result_screen.dart' show RibuanInputFormatter;

/// Layar "Pengaturan".
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editInitial(BuildContext context) async {
    final state = context.read<AppState>();
    final ctrl = TextEditingController(text: state.initialBalance == 0 ? '' : ribuan(state.initialBalance));
    final res = await showAppSheet<int>(context, _balanceSheet(context, ctrl));
    if (res != null) await state.setInitialBalance(res);
  }

  Widget _balanceSheet(BuildContext context, TextEditingController ctrl) {
    final p = context.p;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetGrabber(),
              const SizedBox(height: 14),
              Text('Ubah saldo awal',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 12),
              _BalanceField(controller: ctrl),
              const SizedBox(height: 8),
              Text('Tidak dihitung sebagai pemasukan.',
                  style: TextStyle(fontSize: 12, color: p.mute)),
              const SizedBox(height: 16),
              PrimaryButton('Simpan', onTap: () => Navigator.of(context).pop(parseRibuan(ctrl.text))),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _reset(BuildContext context) async {
    final state = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reset semua data?', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.ink)),
        content: Text('Semua transaksi dan kategori buatanmu akan dihapus. Tindakan ini tidak bisa dibatalkan.',
            style: TextStyle(color: ctx.p.mute)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal', style: TextStyle(fontWeight: FontWeight.w700, color: ctx.p.mute)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Reset', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.cOut)),
          ),
        ],
      ),
    );
    if (ok == true) await state.resetAll();
  }

  Future<void> _addCategory(BuildContext context) async {
    final state = context.read<AppState>();
    final res = await showAppSheet<({String name, String type, String icon, String color})>(
      context,
      const _CategorySheet(),
    );
    if (res != null) {
      await state.addCategory(res.name, res.type, res.icon, res.color);
    }
  }

  Future<void> _editCategory(BuildContext context, Category c) async {
    final state = context.read<AppState>();
    final res = await showAppSheet<({String name, String type, String icon, String color})>(
      context,
      _CategorySheet(existing: c),
    );
    if (res != null) {
      await state.updateCategory(Category(id: c.id, name: res.name, type: c.type, icon: res.icon, color: res.color));
    }
  }

  Future<void> _deleteCategory(BuildContext context, Category c, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus kategori ${c.name}?', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.ink)),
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
    if (ok != true) return;
    final done = await state.deleteCategory(c.id);
    if (!done && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori masih dipakai transaksi. Hapus transaksinya dulu.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        Text('Pengaturan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.ink)),
        const SizedBox(height: 14),
        OutlineCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _row(
                p,
                'Saldo awal',
                GestureDetector(
                  onTap: () => _editInitial(context),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text('${rupiah(state.initialBalance)} ›',
                        style: TextStyle(fontSize: 13, color: p.mute)),
                  ),
                ),
              ),
              Container(height: 1, color: Palette.sep),
              _row(
                p,
                'Widget layar utama',
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WidgetPreviewScreen()),
                  ),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('›', style: TextStyle(fontSize: 20, color: p.mute)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Kategori', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 8),
        OutlineCard(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(14, 4, 8, 8),
          child: Column(
            children: [
              for (var i = 0; i < state.categories.length; i++) ...[
                if (i > 0) Container(height: 1, color: Palette.sep),
                Builder(builder: (context) {
                  final c = state.categories[i];
                  return SizedBox(
                    height: 46,
                    child: Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: catColor(c.color),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
                        ),
                        Text(c.type == 'income' ? 'Masuk' : 'Keluar',
                            style: TextStyle(fontSize: 12, color: p.mute)),
                        GestureDetector(
                          onTap: () => _editCategory(context, c),
                          behavior: HitTestBehavior.opaque,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(child: Text('›', style: TextStyle(fontSize: 20, color: p.mute))),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _deleteCategory(context, c, state),
                          behavior: HitTestBehavior.opaque,
                          child: SizedBox(
                            width: 32,
                            height: 44,
                            child: Center(child: AppIcon('trash', size: 16, color: p.mute)),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              const SizedBox(height: 2),
              GestureDetector(
                onTap: () => _addCategory(context),
                child: Container(
                  height: 44,
                  margin: const EdgeInsets.only(right: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.line, width: 2),
                  ),
                  child: Text('+ Tambah kategori',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.brand)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Tampilan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 8),
        OutlineCard(
          radius: 14,
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _themeBtn(context, 'Terang', !state.dark, () => state.setDark(false)),
              _themeBtn(context, 'Gelap', state.dark, () => state.setDark(true)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Data', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _reset(context),
          child: Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.cOut),
            ),
            child: Text('Reset semua data',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.cOut)),
          ),
        ),
        const SizedBox(height: 2),
        Text('Data hanya tersimpan di HP ini. Reset tidak bisa dibatalkan.',
            style: TextStyle(fontSize: 12, color: p.mute)),
      ],
    );
  }

  Widget _row(Palette p, String label, Widget trailing) => SizedBox(
        height: 46,
        child: Row(
          children: [
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
            const Spacer(),
            trailing,
          ],
        ),
      );

  Widget _themeBtn(BuildContext context, String label, bool active, VoidCallback onTap) {
    final p = context.p;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? p.brand : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: active ? p.onbrand : p.mute,
              )),
        ),
      ),
    );
  }
}

class _BalanceField extends StatelessWidget {
  final TextEditingController controller;
  const _BalanceField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.brand, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saldo awal (Rp)', style: TextStyle(fontSize: 13, color: p.mute)),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [RibuanInputFormatter()],
            style: tabular(TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: p.ink)),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: '0',
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySheet extends StatefulWidget {
  final Category? existing;
  const _CategorySheet({this.existing});

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late TextEditingController name;
  late String type;
  late String icon;
  late String color;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    name = TextEditingController(text: e?.name ?? '');
    type = e?.type ?? 'expense';
    icon = e?.icon ?? 'other';
    color = e?.color ?? kCategoryColors.first;
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: SheetGrabber()),
                const SizedBox(height: 14),
                Text(widget.existing == null ? 'Tambah kategori' : 'Ubah kategori',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
                const SizedBox(height: 12),
                TextField(
                  controller: name,
                  autofocus: true,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
                  decoration: InputDecoration(
                    hintText: 'Nama kategori',
                    hintStyle: TextStyle(color: p.mute),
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
                const SizedBox(height: 12),
                if (widget.existing == null)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        _typeBtn('Pengeluaran', 'expense'),
                        _typeBtn('Pemasukan', 'income'),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text('Ikon', style: TextStyle(fontSize: 12, color: p.mute)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final ic in kCategoryIcons)
                      GestureDetector(
                        onTap: () => setState(() => icon = ic),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: p.bg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: icon == ic ? p.brand : Colors.transparent, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: AppIcon(ic, size: 22, color: p.ink),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Warna', style: TextStyle(fontSize: 12, color: p.mute)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in kCategoryColors)
                      GestureDetector(
                        onTap: () => setState(() => color = c),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: catColor(c),
                            shape: BoxShape.circle,
                            border: Border.all(color: color == c ? p.ink : Colors.transparent, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  'Simpan',
                  onTap: () {
                    final n = name.text.trim();
                    if (n.isEmpty) return;
                    Navigator.of(context).pop((name: n, type: type, icon: icon, color: color));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _typeBtn(String label, String id) {
    final p = context.p;
    final active = type == id;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => type = id),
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
                color: active ? (id == 'expense' ? p.cOut : p.cIn) : p.mute,
              )),
        ),
      ),
    );
  }
}
