import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import '../utils/format.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();
  static Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'ucek.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (d) async {
        await d.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (d, v) async {
        await d.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            icon TEXT NOT NULL,
            color TEXT NOT NULL
          )
        ''');
        await d.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            amount INTEGER NOT NULL CHECK(amount > 0),
            categoryId INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
            note TEXT,
            date TEXT NOT NULL,
            source TEXT NOT NULL DEFAULT 'manual',
            receiptPath TEXT
          )
        ''');
        await d.execute('CREATE INDEX idx_tx_date ON transactions(date)');
        await d.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');
        for (final c in kDefaultCategories) {
          await d.insert('categories', c.toMap());
        }
      },
    );
  }

  Future<int?> getSetting(String key) async {
    final rows = await (await db).query('settings', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return int.tryParse(rows.first['value'] as String? ?? '');
  }

  Future<String?> getSettingStr(String key) async {
    final rows = await (await db).query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String? value) async {
    await (await db).insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Category>> categories() async {
    final rows = await (await db).query('categories', orderBy: 'id');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> addCategory(String name, String type, String icon, String color) async {
    return (await db).insert('categories', {'name': name, 'type': type, 'icon': icon, 'color': color});
  }

  Future<void> updateCategory(Category c) async {
    await (await db).update('categories', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  /// Kategori yang masih dipakai transaksi tidak dihapus; mengembalikan false.
  Future<bool> deleteCategory(int id) async {
    final used = Sqflite.firstIntValue(await (await db)
            .rawQuery('SELECT COUNT(*) FROM transactions WHERE categoryId = ?', [id])) ??
        0;
    if (used > 0) return false;
    await (await db).delete('categories', where: 'id = ?', whereArgs: [id]);
    return true;
  }

  Future<List<Tx>> transactions() async {
    final rows = await (await db).query('transactions', orderBy: 'date DESC, id DESC');
    return rows.map(Tx.fromMap).toList();
  }

  Future<int> addTx(Tx t) async => (await db).insert('transactions', t.toMap());

  Future<void> updateTx(Tx t) async {
    await (await db).update('transactions', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<void> deleteTx(int id) async {
    await (await db).delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> resetAll() async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('categories');
      await txn.delete('settings');
      for (final c in kDefaultCategories) {
        await txn.insert('categories', c.toMap());
      }
    });
  }
}

/// Turunan data untuk layar: saldo, ringkasan bulan, statistik.
class Summary {
  static int balance(int initial, List<Tx> txs) =>
      initial +
      txs.where((t) => t.type == 'income').fold<int>(0, (a, t) => a + t.amount) -
      txs.where((t) => t.type == 'expense').fold<int>(0, (a, t) => a + t.amount);

  static bool inMonth(String date, int year, int month) {
    final d = parseIsoDate(date);
    return d.year == year && d.month == month;
  }

  static int incomeThisMonth(List<Tx> txs, DateTime now) => txs
      .where((t) => t.type == 'income' && inMonth(t.date, now.year, now.month))
      .fold<int>(0, (a, t) => a + t.amount);

  static int expenseThisMonth(List<Tx> txs, DateTime now) => txs
      .where((t) => t.type == 'expense' && inMonth(t.date, now.year, now.month))
      .fold<int>(0, (a, t) => a + t.amount);

  static int expenseToday(List<Tx> txs, DateTime now) {
    final today = isoDate(now);
    return txs
        .where((t) => t.type == 'expense' && t.date == today)
        .fold<int>(0, (a, t) => a + t.amount);
  }

  /// Total pengeluaran 7 hari terakhir, urut tertua -> hari ini.
  static List<({DateTime day, int total})> expenseLast7Days(List<Tx> txs, DateTime now) {
    final map = <String, int>{};
    for (final t in txs) {
      if (t.type == 'expense') map[t.date] = (map[t.date] ?? 0) + t.amount;
    }
    final out = <({DateTime day, int total})>[];
    for (var i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day - i);
      out.add((day: d, total: map[isoDate(d)] ?? 0));
    }
    return out;
  }

  /// Total pengeluaran per kategori pada bulan tertentu, urut terbesar.
  static List<({Category cat, int total, double pct})> byCategory(
    List<Tx> txs,
    List<Category> cats,
    int year,
    int month,
  ) {
    final byId = {for (final c in cats) c.id: c};
    final totals = <int, int>{};
    for (final t in txs) {
      if (t.type != 'expense' || !inMonth(t.date, year, month)) continue;
      totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
    }
    final sum = totals.values.fold<int>(0, (a, b) => a + b);
    final list = totals.entries
        .where((e) => byId.containsKey(e.key))
        .map((e) => (cat: byId[e.key]!, total: e.value, pct: sum == 0 ? 0.0 : e.value / sum))
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    return list;
  }

  /// Filter riwayat: bulan (null = semua), jenis, kategori, kata kunci.
  static List<Tx> filter(
    List<Tx> txs, {
    int? year,
    int? month,
    String? type,
    int? categoryId,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    return txs.where((t) {
      if (year != null && month != null && !inMonth(t.date, year, month)) return false;
      if (type != null && t.type != type) return false;
      if (categoryId != null && t.categoryId != categoryId) return false;
      if (q.isNotEmpty) {
        final hay = '${t.note ?? ''} ${t.amount}'.toLowerCase();
        if (!hay.contains(q) && !ribuan(t.amount).contains(q)) return false;
      }
      return true;
    }).toList();
  }

  /// Kelompokkan per tanggal, urut terbaru.
  static List<({String date, List<Tx> rows})> groupByDate(List<Tx> txs) {
    final map = <String, List<Tx>>{};
    for (final t in txs) {
      map.putIfAbsent(t.date, () => []).add(t);
    }
    final keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final k in keys) (date: k, rows: map[k]!)];
  }
}
