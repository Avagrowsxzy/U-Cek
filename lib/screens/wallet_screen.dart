import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/database.dart';
import '../data/wallet_catalog.dart';
import '../models/models.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'receipt_result_screen.dart' show RibuanInputFormatter;

Future<void> openWalletScreen(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WalletScreen()),
    );

Future<void> openTransferSheet(BuildContext context) =>
    showAppSheet<void>(context, const TransferSheet());

Future<void> openWalletEditSheet(BuildContext context, Wallet w) => showAppSheet<void>(
      context,
      _WalletEditSheet(existing: w, logo: w.logo),
    );

/// Layar kelola dompet: saldo per dompet, tambah/edit/hapus, pindah saldo.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final state = context.read<AppState>();
    final preset = await showAppSheet<WalletPreset>(context, const _CatalogSheet());
    if (preset == null || !context.mounted) return;
    if (preset.name.isEmpty) {
      await showAppSheet<void>(context, _WalletEditSheet(logo: preset.logo));
      return;
    }
    await state.addWallet(preset.name, preset.logo);
  }

  Future<void> _edit(BuildContext context, Wallet w) => openWalletEditSheet(context, w);

  Future<void> _deleteTransfer(BuildContext context, Transfer t, AppState state) async {
    final from = state.wallet(t.fromId)?.name ?? '-';
    final to = state.wallet(t.toId)?.name ?? '-';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus pindah saldo?', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.ink)),
        content: Text('$from → $to · ${rupiah(t.amount)}', style: TextStyle(color: ctx.p.mute)),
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
    if (ok == true) await state.deleteTransfer(t.id!);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final rows = Summary.walletBalances(state.wallets, state.txs, state.transfers);
    final transfers = state.transfers;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(child: AppIcon('chevronLeft', color: p.ink, size: 26)),
                  ),
                ),
                const SizedBox(width: 8),
                Text('Dompet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.ink)),
                const Spacer(),
                Text('Total ${rupiah(state.balance)}',
                    style: tabular(TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.mute))),
              ],
            ),
            const SizedBox(height: 12),
            OutlineCard(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) Container(height: 1, color: Palette.sep),
                    Builder(builder: (context) {
                      final w = rows[i].wallet;
                      final b = rows[i].balance;
                      return GestureDetector(
                        onTap: () => _edit(context, w),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              WalletBadge(logo: w.logo, label: w.name),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(w.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
                              ),
                              Text(rupiah(b),
                                  style: tabular(TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: b < 0 ? p.cOut : p.ink))),
                              const SizedBox(width: 6),
                              Text('›', style: TextStyle(fontSize: 20, color: p.mute)),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _add(context),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.brand, width: 2),
                      ),
                      child: Text('+ Tambah dompet',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.brand)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: state.wallets.length < 2 ? null : () => openTransferSheet(context),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: state.wallets.length < 2 ? p.line : p.brand, width: 2),
                      ),
                      child: Text('Pindah saldo',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: state.wallets.length < 2 ? p.mute : p.brand)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Ketuk dompet untuk ubah nama, saldo awal, atau hapus.',
                style: TextStyle(fontSize: 12, color: p.mute)),
            if (transfers.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('Pindah saldo terakhir',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
              const SizedBox(height: 8),
              OutlineCard(
                radius: 18,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    for (var i = 0; i < transfers.length; i++) ...[
                      if (i > 0) Container(height: 1, color: Palette.sep),
                      Builder(builder: (context) {
                        final t = transfers[i];
                        final from = state.wallet(t.fromId)?.name ?? '-';
                        final to = state.wallet(t.toId)?.name ?? '-';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$from → $to',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 13, fontWeight: FontWeight.w600, color: p.ink)),
                                    Text(
                                      t.note?.isNotEmpty == true
                                          ? '${labelTanggalForm(parseIsoDate(t.date))} · ${t.note}'
                                          : labelTanggalForm(parseIsoDate(t.date)),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 12, color: p.mute),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(rupiah(t.amount),
                                  style: tabular(TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w700, color: p.ink))),
                              GestureDetector(
                                onTap: () => _deleteTransfer(context, t, state),
                                behavior: HitTestBehavior.opaque,
                                child: SizedBox(
                                  width: 36,
                                  height: 40,
                                  child: Center(child: AppIcon('trash', size: 16, color: p.mute)),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Sheet pilih dompet dari katalog (E-wallet & Bank) — logo otomatis.
class _CatalogSheet extends StatefulWidget {
  const _CatalogSheet();

  @override
  State<_CatalogSheet> createState() => _CatalogSheetState();
}

class _CatalogSheetState extends State<_CatalogSheet> {
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final q = search.text.trim().toLowerCase();
    final list = kWalletPresets.where((w) => q.isEmpty || w.name.toLowerCase().contains(q)).toList();
    final exact = kWalletPresets.any((w) => w.name.toLowerCase() == q);
    final h = MediaQuery.of(context).size.height * 0.82;

    Widget header(String label) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.mute)),
        );

    Widget tile(String name, String logo) => GestureDetector(
          onTap: () => Navigator.of(context).pop(WalletPreset(name: name, logo: logo, group: 'custom')),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                WalletBadge(logo: logo, label: name),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
                ),
                AppIcon('chevronRight', size: 18, color: p.mute),
              ],
            ),
          ),
        );

    final ewallet = list.where((w) => w.group == 'ewallet').toList();
    final bank = list.where((w) => w.group == 'bank').toList();
    final children = <Widget>[
      if (q.isNotEmpty && !exact)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: tile(search.text.trim(), ''),
        ),
      if (ewallet.isNotEmpty) header('E-Wallet'),
      for (final w in ewallet) tile(w.name, w.logo),
      if (bank.isNotEmpty) header('Bank'),
      for (final w in bank) tile(w.name, w.logo),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text('Tidak ditemukan. Ketik nama untuk dompet tanpa logo.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: p.mute)),
          ),
        ),
    ];

    return SizedBox(
      height: h,
      child: Container(
        decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SheetGrabber(),
              const SizedBox(height: 14),
              Text('Tambah dompet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 10),
              TextField(
                controller: search,
                onChanged: (_) => setState(() {}),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
                decoration: InputDecoration(
                  hintText: 'Cari bank / e-wallet…',
                  hintStyle: TextStyle(color: p.mute),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: AppIcon('search', size: 18, color: p.mute),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
              const SizedBox(height: 6),
              Expanded(child: ListView(children: children)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sheet edit/tambah dompet: nama + saldo awal, opsional hapus.
class _WalletEditSheet extends StatefulWidget {
  final Wallet? existing;
  final String logo;
  const _WalletEditSheet({this.existing, required this.logo});

  @override
  State<_WalletEditSheet> createState() => _WalletEditSheetState();
}

class _WalletEditSheetState extends State<_WalletEditSheet> {
  late TextEditingController name;
  late TextEditingController balance;
  late int currentBalance;
  late String prefill;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    name = TextEditingController(text: e?.name ?? '');
    if (e == null) {
      currentBalance = 0;
    } else {
      final state = context.read<AppState>();
      currentBalance = Summary.walletBalance(e, state.txs, state.transfers);
    }
    prefill = currentBalance <= 0 ? '' : ribuan(currentBalance);
    balance = TextEditingController(text: prefill);
  }

  @override
  void dispose() {
    name.dispose();
    balance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    final n = name.text.trim();
    if (n.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama dompet belum diisi')));
      return;
    }
    final saldo = parseRibuan(balance.text);
    final e = widget.existing;
    if (e == null) {
      await state.addWallet(n, widget.logo);
      final added = state.wallets.isNotEmpty ? state.wallets.last : null;
      if (added != null && saldo != 0) await state.updateWallet(added.copyWith(initial: saldo));
    } else {
      final raw = balance.text;
      await state.updateWallet(e.copyWith(name: n));
      final latest = state.wallet(e.id) ?? e;
      if (raw != prefill) await state.setWalletBalance(latest, saldo);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final state = context.read<AppState>();
    final e = widget.existing!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus dompet ${e.name}?', style: TextStyle(fontWeight: FontWeight.w800, color: ctx.p.ink)),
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
    final done = await state.deleteWallet(e.id);
    if (!mounted) return;
    if (!done) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dompet masih dipakai transaksi/transfer. Hapus datanya dulu.')),
      );
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final e = widget.existing;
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
                Row(
                  children: [
                    if (e != null || widget.logo.isNotEmpty) ...[
                      WalletBadge(logo: widget.logo, label: e?.name ?? name.text, width: 52, height: 38),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(e == null ? 'Tambah dompet' : 'Ubah dompet',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: name,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
                  decoration: InputDecoration(
                    hintText: 'Nama dompet (mis. BCA 2)',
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.brand, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Saldo sekarang (Rp)', style: TextStyle(fontSize: 12, color: p.mute)),
                      TextField(
                        controller: balance,
                        keyboardType: TextInputType.number,
                        inputFormatters: [RibuanInputFormatter()],
                        style: tabular(TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: p.ink)),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: '0',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                    e == null
                        ? 'Isi uang yang ada di dompet ini sekarang. Tidak dihitung sebagai pemasukan.'
                        : 'Saldo awal saat ini ${rupiah(e.initial)}; disesuaikan otomatis agar saldo jadi nilai di atas.',
                    style: TextStyle(fontSize: 12, color: p.mute)),
                const SizedBox(height: 16),
                if (e != null && state.wallets.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: _delete,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.cOut, width: 2),
                        ),
                        child: Text('Hapus dompet',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.cOut)),
                      ),
                    ),
                  ),
                PrimaryButton('Simpan', onTap: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sheet pindah saldo antar dompet.
class TransferSheet extends StatefulWidget {
  const TransferSheet({super.key});

  @override
  State<TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends State<TransferSheet> {
  int? fromId;
  int? toId;
  final amount = TextEditingController();
  final note = TextEditingController();
  late DateTime date;

  @override
  void initState() {
    super.initState();
    date = DateTime.now();
    final ws = context.read<AppState>().wallets;
    if (ws.isNotEmpty) fromId = ws.first.id;
    if (ws.length > 1) toId = ws[1].id;
  }

  @override
  void dispose() {
    amount.dispose();
    note.dispose();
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

  Future<void> _save() async {
    final state = context.read<AppState>();
    final f = fromId;
    final t = toId;
    if (f == null || t == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih dompet asal dan tujuan')));
      return;
    }
    if (f == t) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih dompet tujuan yang berbeda')));
      return;
    }
    final value = parseRibuan(amount.text);
    if (value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi nominal dulu')));
      return;
    }
    final from = state.wallet(f);
    final saldo = from == null ? 0 : Summary.walletBalance(from, state.txs, state.transfers);
    if (saldo < value) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saldo dompet asal tidak cukup')));
      return;
    }
    await state.addTransfer(Transfer(
      fromId: f,
      toId: t,
      amount: value,
      date: isoDate(date),
      note: note.text.trim().isEmpty ? null : note.text.trim(),
    ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final wallets = state.wallets;
    final from = fromId != null ? state.wallet(fromId!) : null;
    final saldo = from == null ? 0 : Summary.walletBalance(from, state.txs, state.transfers);

    Widget chips(int? selected, ValueChanged<int> onPick) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final w in wallets)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: WalletChip(
                    wallet: w,
                    selected: selected == w.id,
                    onTap: () => onPick(w.id),
                  ),
                ),
            ],
          ),
        );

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
                Text('Pindah saldo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
                const SizedBox(height: 12),
                Text('Dari', style: TextStyle(fontSize: 12, color: p.mute)),
                const SizedBox(height: 6),
                chips(fromId, (id) => setState(() => fromId = id)),
                const SizedBox(height: 6),
                Text('Saldo: ${rupiah(saldo)}',
                    style: tabular(TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.mute))),
                const SizedBox(height: 12),
                Text('Ke', style: TextStyle(fontSize: 12, color: p.mute)),
                const SizedBox(height: 6),
                chips(toId, (id) => setState(() => toId = id)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.brand, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nominal (Rp)', style: TextStyle(fontSize: 12, color: p.mute)),
                      TextField(
                        controller: amount,
                        autofocus: false,
                        keyboardType: TextInputType.number,
                        inputFormatters: [RibuanInputFormatter()],
                        style: tabular(TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: p.ink)),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: '0',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    GestureDetector(
                      onTap: _pickDate,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.line),
                        ),
                        child: Text(labelTanggalForm(date),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: note,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: p.ink),
                        decoration: InputDecoration(
                          hintText: 'Catatan (opsional)',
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
                const SizedBox(height: 16),
                PrimaryButton('Pindahkan', onTap: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}