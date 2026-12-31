import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:ucek/data/app_state.dart';
import 'package:ucek/models/models.dart';
import 'package:ucek/screens/history_screen.dart';
import 'package:ucek/screens/home_screen.dart';
import 'package:ucek/screens/settings_screen.dart';
import 'package:ucek/screens/stats_screen.dart';
import 'package:ucek/screens/wallet_screen.dart';
import 'package:ucek/theme/palette.dart';

Future<void> _loadFredoka() async {
  final loader = FontLoader('Fredoka');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Fredoka-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(Uint8List.fromList(bytes))));
  }
  await loader.load();
}

AppState _state({required bool withData}) {
  final s = AppState()
    ..loading = false
    ..firstRun = false
    ..wallets = [
      Wallet(id: 1, name: 'Cash', logo: 'cash', initial: withData ? 2500000 : 0, sort: 0),
      ...kDefaultWallets.skip(1),
    ]
    ..categories = kDefaultCategories;
  if (withData) {
    final now = DateTime.now();
    String d(int ago) {
      final x = DateTime(now.year, now.month, now.day - ago);
      return '${x.year.toString().padLeft(4, '0')}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
    }

    s.txs = [
      Tx(type: 'expense', amount: 1250000, categoryId: 1, note: 'Belanja bulanan panjang sekali', date: d(0)),
      Tx(type: 'income', amount: 9500000, categoryId: 4, note: 'Gaji', date: d(0)),
      Tx(type: 'expense', amount: 85000, categoryId: 3, note: 'Kopi', date: d(1)),
      Tx(type: 'expense', amount: 42000, categoryId: 2, note: 'Ojek', date: d(2)),
      Tx(type: 'expense', amount: 210000, categoryId: 6, note: 'Lain-lain', date: d(4)),
      Tx(type: 'expense', amount: 99000, categoryId: 3, walletId: 2, note: 'Jajan', date: d(6)),
      Tx(type: 'expense', amount: 66000, categoryId: 1, note: 'Makan', date: d(5)),
    ];
    s.transfers = [
      Transfer(fromId: 1, toId: 2, amount: 100000, date: d(1)),
    ];
  }
  return s;
}

void main() {
  setUpAll(_loadFredoka);

  for (final dark in [false, true]) {
    for (final width in [360.0, 390.0]) {
      final themeName = dark ? 'gelap' : 'terang';
      for (final withData in [false, true]) {
        final dataName = withData ? 'ada data' : 'kosong';

        testWidgets('layout $themeName ${width.toInt()} $dataName tanpa overflow', (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final state = _state(withData: withData);
          final screens = <Widget>[
            HomeScreen(onLihatSemua: () {}),
            const HistoryScreen(),
            const StatsScreen(),
            const SettingsScreen(),
            const WalletScreen(),
          ];

          for (final screen in screens) {
            await tester.pumpWidget(
              ChangeNotifierProvider<AppState>.value(
                value: state,
                child: MaterialApp(
                  theme: buildTheme(dark),
                  home: Scaffold(
                    body: SafeArea(bottom: false, child: screen),
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 900));
            expect(tester.takeException(), isNull,
                reason: '$themeName $width $dataName ${screen.runtimeType}');
          }
          // Dispose layar supaya timer Beranda dibatalkan.
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  }
}
