import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/database.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/add_sheet.dart';
import '../widgets/common.dart';
import 'wallet_screen.dart';

/// Pesan balon Beranda. Pesan saldo hanya muncul saat saldo > 0.
List<String> homeMessages(int balance, int expenseToday) => [
      'Ayo catat pengeluaranmu!',
      'Hari ini udah jajan ${rupiah(expenseToday)}',
      if (balance > 0) 'Sisa saldomu masih aman, kok',
      'Jangan lupa minum, ya!',
      'Hemat dikit, senangnya banyak',
    ];

/// Layar "Beranda" — sesuai desain.
class HomeScreen extends StatefulWidget {
  final VoidCallback onLihatSemua;
  const HomeScreen({super.key, required this.onLihatSemua});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  int _msg = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _msg++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<String> _messages(int balance, int expenseToday) => homeMessages(balance, expenseToday);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final now = DateTime.now();
    final income = Summary.incomeThisMonth(state.txs, now);
    final expense = Summary.expenseThisMonth(state.txs, now);
    final expenseToday = Summary.expenseToday(state.txs, now);
    final recent = state.txs.take(5).toList();
    final messages = _messages(state.balance, expenseToday);
    final message = messages[_msg % messages.length];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        PageHeader(title: 'U-Cek', message: message),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(color: p.brand, borderRadius: BorderRadius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Saldo saat ini',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500, color: p.onbrand)),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: RollNumber(
                              state.balance,
                              style: tabular(TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                                color: p.onbrand,
                              )),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _miniCard(
                            p,
                            'Masuk bulan ini',
                            '+${ribuan(income)}',
                            p.cIn,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _miniCard(
                            p,
                            'Keluar bulan ini',
                            '−${ribuan(expense)}',
                            p.cOut,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                top: 8,
                child: Image.asset('assets/images/kucing.png',
                    width: 84, height: 94, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _walletCard(p, state),
        const SizedBox(height: 18),
        Row(
          children: [
            Text('Transaksi terbaru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
            const Spacer(),
            GestureDetector(
              onTap: widget.onLihatSemua,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('Lihat semua',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.brand)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          OutlineCard(
            radius: 20,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Belum ada transaksi',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                const SizedBox(height: 4),
                Text('Ketuk tombol + untuk mencatat pengeluaran pertamamu.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: p.mute)),
              ],
            ),
          )
        else
          OutlineCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < recent.length; i++) ...[
                  if (i > 0) Container(height: 1, color: Palette.sep),
                  TxRow(tx: recent[i]),
                ],
              ],
            ),
          ),
        const SizedBox(height: 12),
        // CTA kecil saat kosong.
        if (recent.isEmpty)
          GestureDetector(
            onTap: () => openAddSheet(context),
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.brand, width: 2),
              ),
              child: Text('Catat transaksi',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.brand)),
            ),
          ),
      ],
    );
  }

  Widget _walletCard(Palette p, AppState state) {
    final rows = Summary.walletBalances(state.wallets, state.txs, state.transfers);
    final shown = rows.length > 5 ? rows.sublist(0, 5) : rows;
    return OutlineCard(
      radius: 20,
      border: 2,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Dompetku',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
              const Spacer(),
              GestureDetector(
                onTap: () => openWalletScreen(context),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('Kelola ›',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.brand)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final r in shown)
            GestureDetector(
              onTap: () => openWalletEditSheet(context, r.wallet),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    WalletBadge(logo: r.wallet.logo, label: r.wallet.name),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(r.wallet.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink)),
                    ),
                    const SizedBox(width: 8),
                    Text(rupiah(r.balance),
                        style: tabular(TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: r.balance < 0 ? p.cOut : p.ink))),
                  ],
                ),
              ),
            ),
          if (rows.length > shown.length)
            GestureDetector(
              onTap: () => openWalletScreen(context),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text('Lihat semua dompet (${rows.length}) ›',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.brand)),
              ),
            ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: state.wallets.length < 2 ? null : () => openTransferSheet(context),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: state.wallets.length < 2 ? p.line : p.brand, width: 2),
              ),
              child: Text('Pindah saldo',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: state.wallets.length < 2 ? p.mute : p.brand)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniCard(Palette p, String label, String value, Color tone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: p.mute)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: tabular(TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: tone))),
          ),
        ],
      ),
    );
  }
}
