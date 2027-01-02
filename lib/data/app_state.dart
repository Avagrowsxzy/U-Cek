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
  List<Category> categories = [];
  List<Wallet> wallets = [];
  List<Tx> txs = [];
  List<Transfer> transfers = [];

  /// Aksi dari klik widget / notifikasi yang belum ditangani UI.
  AppEvent? pendingEvent;

  Future<void> load() async {
    final firstRunVal = await _db.getSettingStr('firstRunDone');
    firstRun = firstRunVal != '1';
    dark = await _db.getSettingStr('theme') == 'dark';
    categories = await _db.categories();
    wallets = await _db.wallets();
    txs = await _db.transactions();
    transfers = await _db.transfers();
    loading = false;
    notifyListeners();
    _pushWidget();
  }

  int get balance => Summary.totalBalance(wallets, txs, transfers);

  Wallet? wallet(int id) {
    for (final w in wallets) {
      if (w.id == id) return w;
    }
    return null;
  }

  Category? category(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String categoryName(int id) => category(id)?.name ?? 'Lainnya';

  Future<void> completeFirstRun(int? initial) async {
    final cash = wallets.isNotEmpty ? wallets.first : null;
    if (cash != null && (initial ?? 0) != 0) {
      await _db.updateWallet(cash.copyWith(initial: initial));
      wallets = await _db.wallets();
    }
    await _db.setSetting('firstRunDone', '1');
    firstRun = false;
    notifyListeners();
    _pushWidget();
  }

  Future<void> addWallet(String name, String logo) async {
    await _db.addWallet(name, logo);
    wallets = await _db.wallets();
    notifyListeners();
  }

  Future<void> updateWallet(Wallet w) async {
    await _db.updateWallet(w);
    wallets = await _db.wallets();
    notifyListeners();
    _pushWidget();
  }

  /// Set saldo dompet sekarang (menyesuaikan saldo awal, transaksi tetap).
  Future<void> setWalletBalance(Wallet w, int target) async {
    await updateWallet(w.copyWith(
      initial: Summary.walletInitialForBalance(w, target, txs, transfers),
    ));
  }

  Future<bool> deleteWallet(int id) async {
    final ok = await _db.deleteWallet(id);
    if (ok) {
      wallets = await _db.wallets();
      notifyListeners();
      _pushWidget();
    }
    return ok;
  }

  Future<void> addTransfer(Transfer t) async {
    await _db.addTransfer(t);
    transfers = await _db.transfers();
    notifyListeners();
    _pushWidget();
  }

  Future<void> deleteTransfer(int id) async {
    await _db.deleteTransfer(id);
    transfers = await _db.transfers();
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
    firstRun = true;
    categories = await _db.categories();
    wallets = await _db.wallets();
    txs = [];
    transfers = [];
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
