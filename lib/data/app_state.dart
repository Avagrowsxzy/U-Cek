import 'package:flutter/foundation.dart' show ChangeNotifier, kIsWeb;
import 'package:home_widget/home_widget.dart';

import '../models/models.dart';
import '../utils/format.dart';
import 'database.dart';

enum AppEvent { addTx, scan, home }

class AppState extends ChangeNotifier {
  final AppDb _db = AppDb.instance;

  bool loading = true;
  bool firstRun = false;
  bool dark = false;
  int initialBalance = 0;
  List<Category> categories = [];
  List<Tx> txs = [];

  /// Aksi dari klik widget / notifikasi yang belum ditangani UI.
  AppEvent? pendingEvent;

  Future<void> load() async {
    final firstRunVal = await _db.getSettingStr('firstRunDone');
    firstRun = firstRunVal != '1';
    dark = await _db.getSettingStr('theme') == 'dark';
    initialBalance = await _db.getSetting('initialBalance') ?? 0;
    categories = await _db.categories();
    txs = await _db.transactions();
    loading = false;
    notifyListeners();
    _pushWidget();
  }

  int get balance => Summary.balance(initialBalance, txs);

  Category? category(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String categoryName(int id) => category(id)?.name ?? 'Lainnya';

  Future<void> completeFirstRun(int? initial) async {
    initialBalance = initial ?? 0;
    await _db.setSetting('initialBalance', '$initialBalance');
    await _db.setSetting('firstRunDone', '1');
    firstRun = false;
    notifyListeners();
    _pushWidget();
  }

  Future<void> setInitialBalance(int value) async {
    initialBalance = value;
    await _db.setSetting('initialBalance', '$value');
    notifyListeners();
    _pushWidget();
  }

  Future<void> setDark(bool value) async {
    dark = value;
    await _db.setSetting('theme', value ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> addTx(Tx t) async {
    await _db.addTx(t);
    txs = await _db.transactions();
    notifyListeners();
    _pushWidget();
  }

  Future<void> updateTx(Tx t) async {
    await _db.updateTx(t);
    txs = await _db.transactions();
    notifyListeners();
    _pushWidget();
  }

  Future<void> deleteTx(int id) async {
    await _db.deleteTx(id);
    txs = await _db.transactions();
    notifyListeners();
    _pushWidget();
  }

  Future<int> addCategory(String name, String type, String icon, String color) async {
    final id = await _db.addCategory(name, type, icon, color);
    categories = await _db.categories();
    notifyListeners();
    return id;
  }

  Future<void> updateCategory(Category c) async {
    await _db.updateCategory(c);
    categories = await _db.categories();
    notifyListeners();
  }

  Future<bool> deleteCategory(int id) async {
    final ok = await _db.deleteCategory(id);
    if (ok) {
      categories = await _db.categories();
      notifyListeners();
    }
    return ok;
  }

  Future<void> resetAll() async {
    await _db.resetAll();
    dark = false;
    initialBalance = 0;
    firstRun = true;
    categories = await _db.categories();
    txs = [];
    notifyListeners();
    _pushWidget();
  }

  void consumeEvent() {
    pendingEvent = null;
  }

  void fireEvent(AppEvent e) {
    pendingEvent = e;
    notifyListeners();
  }

  set initialPendingEvent(AppEvent? e) => pendingEvent = e;

  /// Kirim data ke widget layar utama (Android RemoteViews membaca key ini).
  Future<void> _pushWidget() async {
    if (kIsWeb) return;
    try {
      final now = DateTime.now();
      await HomeWidget.saveWidgetData<String>('balance', rupiah(balance));
      await HomeWidget.saveWidgetData<String>('today', rupiah(Summary.expenseToday(txs, now)));
      await HomeWidget.saveWidgetData<bool>('dark', dark);
      await HomeWidget.updateWidget(androidName: 'UcekWidgetProvider', name: 'UcekWidgetProvider');
      await HomeWidget.updateWidget(androidName: 'UcekAddWidgetProvider', name: 'UcekAddWidgetProvider');
    } catch (_) {
      // Widget hanya Android; abaikan di platform lain.
    }
  }
}
