import 'package:material_ui/material_ui.dart';
import 'package:home_widget/home_widget.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/database.dart';
import '../theme/icons.dart';
import '../utils/format.dart';
import 'common.dart';

/// Layar "Widget di layar utama": pratinjau dua ukuran + pasang widget.
class WidgetPreviewScreen extends StatelessWidget {
  const WidgetPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final today = Summary.expenseToday(state.txs, DateTime.now());
    const wallpaper = Color(0xFF5B7C85);

    return Scaffold(
      backgroundColor: wallpaper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: AppIcon('arrowLeft', size: 22, color: Colors.white.withValues(alpha: 0.9)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('Widget DompetKu di layar utama',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
              const SizedBox(height: 18),
              // Widget lebar.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.brand,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: p.onbrand, width: 2),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Saldo DompetKu',
                                  style: TextStyle(fontSize: 12, color: p.onbrand)),
                              Text(rupiah(state.balance),
                                  style: tabular(TextStyle(
                                      fontSize: 32, fontWeight: FontWeight.w800, color: p.onbrand))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Keluar hari ini', style: TextStyle(fontSize: 12, color: p.onbrand)),
                              Text(rupiah(today),
                                  style: tabular(TextStyle(
                                      fontSize: 18, fontWeight: FontWeight.w800, color: p.onbrand))),
                            ],
                          ),
                        ),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: p.onbrand, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: AppIcon('camera', size: 22, color: p.onbrand),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: p.accent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: AppIcon('plus', size: 24, color: p.onaccent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1.15,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.card,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: p.brand, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Saldo', style: TextStyle(fontSize: 12, color: p.mute)),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(rupiah(state.balance),
                                      style: tabular(TextStyle(
                                          fontSize: 22, fontWeight: FontWeight.w800, color: p.ink))),
                                ),
                              ],
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: p.accent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                alignment: Alignment.center,
                                child: AppIcon('plus', size: 24, color: p.onaccent),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1.15,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.brand,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: p.onbrand, width: 2),
                        ),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Saldo DompetKu',
                                    style: TextStyle(fontSize: 11, color: p.onbrand)),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(rupiah(state.balance),
                                      style: tabular(TextStyle(
                                          fontSize: 30, fontWeight: FontWeight.w800, color: p.onbrand))),
                                ),
                              ],
                            ),
                            Positioned(
                              left: 0,
                              bottom: 0,
                              child: Image.asset('assets/images/kucing.png',
                                  width: 76, height: 85, fit: BoxFit.contain),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: p.accent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: AppIcon('plus', size: 22, color: p.onaccent),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton('Pasang widget', onTap: () async {
                try {
                  await HomeWidget.requestPinWidget(androidName: 'UcekWidgetProvider');
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Launcher ini tidak mendukung pemasangan widget dari aplikasi. Tambahkan manual dari home screen.')),
                    );
                  }
                }
              }),
              const SizedBox(height: 10),
              Text('Widget menampilkan saldo, pengeluaran hari ini, serta tombol tambah dan pindai struk.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.8))),
            ],
          ),
        ),
      ),
    );
  }
}
