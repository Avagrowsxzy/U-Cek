import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucek/data/database.dart';
import 'package:ucek/data/wallet_catalog.dart';
import 'package:ucek/models/models.dart';
import 'package:ucek/screens/home_screen.dart';

void main() {
  group('Summary dompet', () {
    const wallets = [
      Wallet(id: 1, name: 'Cash', logo: 'cash', initial: 100000),
      Wallet(id: 2, name: 'DANA', logo: 'dana', initial: 0),
    ];

    test('saldo dompet = saldo awal + pemasukan − pengeluaran + transfer', () {
      final txs = [
        Tx(type: 'expense', amount: 20000, categoryId: 1, walletId: 1, date: '2026-12-28'),
        Tx(type: 'income', amount: 50000, categoryId: 4, walletId: 2, date: '2026-12-28'),
        Tx(type: 'expense', amount: 10000, categoryId: 1, walletId: 2, date: '2026-12-28'),
      ];
      final transfers = [const Transfer(fromId: 1, toId: 2, amount: 30000, date: '2026-12-28')];
      final rows = Summary.walletBalances(wallets, txs, transfers);

      expect(rows[0].balance, 50000); // 100.000 - 20.000 - 30.000
      expect(rows[1].balance, 70000); // 50.000 - 10.000 + 30.000
      expect(Summary.totalBalance(wallets, txs, transfers), 120000);
    });

    test('transfer antar dompet tidak mengubah total saldo', () {
      final transfers = [const Transfer(fromId: 1, toId: 2, amount: 40000, date: '2026-12-28')];
      expect(Summary.totalBalance(wallets, [], transfers), 100000);
    });

    test('set saldo sekarang menyesuaikan saldo awal', () {
      final txs = [Tx(type: 'expense', amount: 150000, categoryId: 1, walletId: 1, date: '2026-12-28')];
      // Cash: 100.000 - 150.000 = -50.000 (minus)
      expect(Summary.walletBalance(wallets[0], txs, []), -50000);
      final newInitial = Summary.walletInitialForBalance(wallets[0], 200000, txs, []);
      final fixed = wallets[0].copyWith(initial: newInitial);
      expect(newInitial, 350000);
      expect(Summary.walletBalance(fixed, txs, []), 200000);
      expect(Summary.totalBalance([fixed, wallets[1]], txs, []), 200000);
    });

    test('dompet bawaan: Cash, Dana, ShopeePay, Gopay', () {
      expect(kDefaultWallets.map((w) => w.name).toList(), ['Cash', 'Dana', 'ShopeePay', 'Gopay']);
    });
  });

  test('semua logo katalog dompet tersedia offline', () {
    expect(kWalletPresets.length, greaterThan(100));
    for (final w in kWalletPresets) {
      expect(w.logo, isNotEmpty, reason: 'logo kosong: ${w.name}');
      expect(File('assets/wallet_logos/${w.logo}.svg').existsSync(), isTrue,
          reason: 'logo hilang: ${w.name} (${w.logo}.svg)');
    }
    expect(File('assets/wallet_logos/NOTICE.txt').existsSync(), isTrue);
  });

  group('homeMessages', () {
    test('pesan saldo muncul saat saldo > 0', () {
      final m = homeMessages(1000, 25000);
      expect(m, contains('Sisa saldomu masih aman, kok'));
      expect(m, contains('Hari ini udah jajan Rp25.000'));
    });

    test('pesan saldo hilang saat saldo <= 0', () {
      final zero = homeMessages(0, 0);
      final neg = homeMessages(-500, 0);
      expect(zero, isNot(contains('Sisa saldomu masih aman, kok')));
      expect(neg, isNot(contains('Sisa saldomu masih aman, kok')));
      expect(zero.length, 4);
    });
  });

  test('aset font, gambar kucing, dan ikon widget ada', () {
    const fonts = [
      'assets/fonts/Fredoka-Regular.ttf',
      'assets/fonts/Fredoka-Medium.ttf',
      'assets/fonts/Fredoka-SemiBold.ttf',
      'assets/fonts/Fredoka-Bold.ttf',
    ];
    for (final f in fonts) {
      expect(File(f).existsSync(), isTrue, reason: 'font hilang: $f');
    }
    expect(File('assets/images/kucing.png').existsSync(), isTrue);
    expect(File('android/app/src/main/res/drawable-nodpi/kucing.png').existsSync(), isTrue);
    // PlusJakartaSans sudah tidak dipakai.
    expect(Directory('assets/fonts').listSync().where((f) => f.path.contains('PlusJakartaSans')),
        isEmpty);
  });

  test('layout widget hanya pakai view yang didukung RemoteViews', () {
    // LayoutInflater RemoteViews menolak kelas tanpa anotasi @RemoteView
    // (mis. <View> dan <Space>), sehingga widget gagal dipasang.
    const allowed = {
      'FrameLayout',
      'LinearLayout',
      'RelativeLayout',
      'GridLayout',
      'TextView',
      'ImageView',
      'Button',
      'ImageButton',
      'ProgressBar',
      'Chronometer',
      'ViewFlipper',
      'ListView',
      'GridView',
      'StackView',
      'AdapterViewFlipper',
      'requestFocus',
    };
    for (final file in [
      'android/app/src/main/res/layout/ucek_widget.xml',
      'android/app/src/main/res/layout/ucek_add_widget.xml',
    ]) {
      final tags = RegExp(r'<(/?)([A-Za-z][A-Za-z0-9_]*)')
          .allMatches(File(file).readAsStringSync())
          .map((m) => m.group(2)!)
          .toSet();
      final bad = tags.difference(allowed);
      expect(bad, isEmpty, reason: '$file pakai view tak didukung RemoteViews: $bad');
    }
  });

  test('widget 2x2: kucing besar, saldo auto-size, tombol +', () {
    final xml =
        File('android/app/src/main/res/layout/ucek_add_widget.xml').readAsStringSync();
    expect(xml, contains('android:layout_width="84dp"'));
    expect(xml, contains('android:layout_height="94dp"'));
    expect(xml, contains('android:autoSizeMinTextSize="20sp"'));
    expect(xml, contains('android:autoSizeMaxTextSize="30sp"'));
    expect(xml, contains('android:id="@+id/widget_add"'));
    expect(xml, contains('android:text="+"'));
    expect(xml, isNot(contains('+  Tambah')));
  });
}
