import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucek/data/database.dart';
import 'package:ucek/models/models.dart';
import 'package:ucek/screens/home_screen.dart';

Tx _tx(String type, int amount, String date) =>
    Tx(type: type, amount: amount, categoryId: 1, date: date);

void main() {
  group('Summary.expenseLast7Days', () {
    final now = DateTime(2026, 12, 28);

    test('urut tertua -> hari ini, hanya pengeluaran dalam 7 hari', () {
      final txs = [
        _tx('expense', 10000, '2026-12-28'), // hari ini
        _tx('expense', 5000, '2026-12-28'),
        _tx('expense', 3000, '2026-12-26'), // 2 hari lalu
        _tx('expense', 7000, '2026-12-22'), // 6 hari lalu (tertua)
        _tx('expense', 9999, '2026-12-21'), // 7 hari lalu -> keluar
        _tx('income', 50000, '2026-12-27'), // pemasukan -> diabaikan
      ];
      final week = Summary.expenseLast7Days(txs, now);

      expect(week.length, 7);
      expect(week.first.day, DateTime(2026, 12, 22));
      expect(week.last.day, DateTime(2026, 12, 28));
      expect(week.map((e) => e.total).toList(), [7000, 0, 0, 0, 3000, 0, 15000]);
    });

    test('tanpa transaksi -> semua nol', () {
      final week = Summary.expenseLast7Days([], now);
      expect(week.length, 7);
      expect(week.every((e) => e.total == 0), isTrue);
    });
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
