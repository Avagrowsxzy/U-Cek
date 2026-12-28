import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/notifications.dart';
import '../widgets/add_sheet.dart';
import '../widgets/common.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'scan_screen.dart';
import 'receipt_result_screen.dart';

/// Shell dengan bottom nav melayang + geser antar tab.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with SingleTickerProviderStateMixin {
  late final PageController _pages = PageController();
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _fade.value = 1;
    WidgetsBinding.instance.addPostFrameCallback((_) => _bindListeners());
  }

  void _bindListeners() {
    // Notifikasi diketuk -> buka sheet tambah.
    Notifications.onTap = () {
      if (mounted) openAddSheet(context);
    };
    // Klik widget -> aksi.
    HomeWidget.widgetClicked.listen((uri) {
      if (uri == null || !mounted) return;
      final aksi = uri.host.isNotEmpty
          ? uri.host
          : uri.path.replaceFirst('/', '');
      if (aksi == 'add') openAddSheet(context);
      if (aksi == 'scan') _openScanFromWidget();
    });
  }

  Future<void> _openScanFromWidget() async {
    final res = await openScanFlow(context);
    if (res != null && mounted) openReceiptResult(context, res);
  }

  void _go(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    _pages.animateToPage(
      i,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _pages.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    // Event dari notifikasi saat app baru dibuka (payload 'add').
    if (state.pendingEvent == AppEvent.addTx) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        state.consumeEvent();
        openAddSheet(context);
      });
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: FadeTransition(
              opacity: _fade,
              child: PageView(
                controller: _pages,
                physics: const ClampingScrollPhysics(),
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  HomeScreen(onLihatSemua: () => _go(1)),
                  const HistoryScreen(),
                  const StatsScreen(),
                  const SettingsScreen(),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(left: 19, right: 19, bottom: 12),
                child: BottomNav(
                  index: _index,
                  onTap: _go,
                  onAdd: () {
                    HapticFeedback.selectionClick();
                    openAddSheet(context);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
