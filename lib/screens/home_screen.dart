import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/database.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/add_sheet.dart';
import '../widgets/common.dart';

/// Layar "Beranda" — sesuai desain.
class HomeScreen extends StatelessWidget {
  final VoidCallback onLihatSemua;
  const HomeScreen({super.key, required this.onLihatSemua});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final now = DateTime.now();
    final income = Summary.incomeThisMonth(state.txs, now);
    final expense = Summary.expenseThisMonth(state.txs, now);
    final recent = state.txs.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
      children: [
        Text(tanggalPanjang(now), style: TextStyle(fontSize: 13, color: p.mute)),
        const SizedBox(height: 2),
        Text('U-Cek', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.ink)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: p.brand, borderRadius: BorderRadius.circular(24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saldo saat ini',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: p.onbrand)),
              const SizedBox(height: 2),
              RollNumber(
                state.balance,
                style: tabular(TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  color: p.onbrand,
                )),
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
        const SizedBox(height: 18),
        Row(
          children: [
            Text('Transaksi terbaru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
            const Spacer(),
            GestureDetector(
              onTap: onLihatSemua,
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
