import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import 'receipt_result_screen.dart' show RibuanInputFormatter;
import '../widgets/common.dart';

/// Layar "Isi saldo awal" (pertama kali buka).
class BalanceScreen extends StatefulWidget {
  final ValueChanged<int?> onDone;
  const BalanceScreen({super.key, required this.onDone});

  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  final ctrl = TextEditingController();

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _done(int? v) {
    widget.onDone(v);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: p.brand, borderRadius: BorderRadius.circular(20)),
                  alignment: Alignment.center,
                  child: Text('D',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: p.onbrand)),
                ),
              ),
              const SizedBox(height: 18),
              Text('Berapa uangmu sekarang?',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.25, color: p.ink)),
              const SizedBox(height: 18),
              Text('Isi jumlah uang yang sudah kamu punya, supaya saldo di Beranda pas sejak awal.',
                  style: TextStyle(fontSize: 14, color: p.mute, height: 1.5)),
              const SizedBox(height: 18),
              Container(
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
                    const SizedBox(height: 6),
                    TextField(
                      controller: ctrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [RibuanInputFormatter()],
                      style: tabular(TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: p.ink)),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: '0',
                        hintStyle: tabular(TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: p.line)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('Tidak dihitung sebagai pemasukan. Bisa diubah nanti di Pengaturan.',
                  style: TextStyle(fontSize: 12, color: p.mute)),
              const Spacer(),
              PrimaryButton('Mulai catat', onTap: () => _done(parseRibuan(ctrl.text))),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: TextButton(
                  onPressed: () => _done(0),
                  child: Text('Lewati, mulai dari Rp0',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.mute)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
