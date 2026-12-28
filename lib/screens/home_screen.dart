import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/database.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/add_sheet.dart';
import '../widgets/common.dart';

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
        _weekCard(p, now, state),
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

  Widget _weekCard(Palette p, DateTime now, AppState state) {
    final week = Summary.expenseLast7Days(state.txs, now);
    final maxDay = week.fold<int>(0, (m, e) => e.total > m ? e.total : m);
    return OutlineCard(
      radius: 20,
      border: 2,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jajan 7 hari terakhir',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < week.length; i++)
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 18,
                        height: maxDay == 0
                            ? 3
                            : (week[i].total / maxDay * 52).clamp(3, 52).toDouble(),
                        decoration: BoxDecoration(
                          color: i == week.length - 1
                              ? const Color(0xFFE09F3E)
                              : const Color(0xFF8FB3B0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < week.length; i++)
                Expanded(
                  child: Text(hariSingkat(week[i].day),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.mute)),
                ),
            ],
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
