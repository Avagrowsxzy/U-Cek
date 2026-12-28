import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/database.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Layar "Statistik": donut chart animasi + urutan kategori terbesar.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late DateTime month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    month = DateTime(now.year, now.month);
  }

  void _shift(int delta) {
    setState(() => month = DateTime(month.year, month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final rows = Summary.byCategory(state.txs, state.categories, month.year, month.month);
    final total = rows.fold<int>(0, (a, r) => a + r.total);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        PageHeader(
          title: 'Statistik',
          message: rows.isEmpty
              ? 'Belum ada pengeluaran bulan ini'
              : '${rows.first.cat.name} paling banyak bulan ini nih!',
        ),
        const SizedBox(height: 16),
        OutlineCard(
          radius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _shift(-1),
                  icon: Text('‹', style: TextStyle(fontSize: 24, color: p.ink, height: 1.2)),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(bulanTahun(month),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _shift(1),
                  icon: Text('›', style: TextStyle(fontSize: 24, color: p.ink, height: 1.2)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey('${month.year}-${month.month}-$total'),
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, _) => CustomPaint(
                    size: const Size(220, 220),
                    painter: _DonutPainter(
                      rows: rows,
                      colors: p.chart,
                      ring: p.line,
                      progress: t,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total keluar', style: TextStyle(fontSize: 12, color: p.mute)),
                    Text(rupiah(total),
                        style: tabular(TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.ink))),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          OutlineCard(
            radius: 20,
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text('Belum ada pengeluaran bulan ini',
                  style: TextStyle(fontSize: 13, color: p.mute)),
            ),
          )
        else
          OutlineCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: p.chart[i % p.chart.length],
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(rows[i].cat.name,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                            const SizedBox(width: 8),
                            Text('${(rows[i].pct * 100).round()}%',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.mute)),
                            const Spacer(),
                            Text(rupiah(rows[i].total),
                                style: tabular(TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700, color: p.ink))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Container(
                            height: 6,
                            color: p.line,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: rows[i].pct.clamp(0.02, 1.0),
                              child: Container(color: p.chart[i % p.chart.length]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<({dynamic cat, int total, double pct})> rows;
  final List<Color> colors;
  final Color ring;
  final double progress;

  _DonutPainter({required this.rows, required this.colors, required this.ring, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = 70.0 * size.width / 220.0;
    final stroke = 24.0 * size.width / 220.0;
    final rect = Rect.fromCircle(center: c, radius: r);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = ring;
    canvas.drawCircle(c, r, base);
    if (rows.isEmpty) return;

    final gap = 0.06; // rad antar segmen
    var start = -math.pi / 2;
    final totalArc = 2 * math.pi * progress;
    for (var i = 0; i < rows.length; i++) {
      final sweep = 2 * math.pi * rows[i].pct;
      final drawSweep = (sweep - gap).clamp(0.0, 2 * math.pi);
      if (drawSweep <= 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = colors[i % colors.length];
      final from = math.max(start + gap / 2, -math.pi / 2);
      final to = math.min(start + gap / 2 + drawSweep, -math.pi / 2 + totalArc);
      if (to > from) {
        canvas.drawArc(rect, from, to - from, false, paint);
      }
      start += sweep;
      if (start > -math.pi / 2 + totalArc) break;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}
