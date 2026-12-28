import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'data/app_state.dart';
import 'data/notifications.dart';
import 'screens/balance_screen.dart';
import 'screens/shell.dart';
import 'theme/palette.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();
  ErrorWidget.builder = (details) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Halaman tidak dapat dibuka. Tutup lalu buka kembali aplikasi.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
  await Notifications.init();
  // Cold start dari ketukan widget: baca intent peluncur.
  _queuedEvent = _widgetEvent(await HomeWidget.initiallyLaunchedFromHomeWidget());
  // Ketukan saat app sudah berjalan.
  HomeWidget.widgetClicked.listen((uri) {
    final e = _widgetEvent(uri);
    if (e != null) _queuedEvent = e;
  });
  runApp(const UcekApp());
}

AppEvent? _queuedEvent;

AppEvent? _widgetEvent(Uri? uri) {
  if (uri == null) return null;
  final action = uri.host.isNotEmpty ? uri.host : uri.path.replaceFirst('/', '');
  if (action == 'add') return AppEvent.addTx;
  if (action == 'scan') return AppEvent.scan;
  return null;
}

class UcekApp extends StatelessWidget {
  const UcekApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final state = AppState()..load();
        if (_queuedEvent != null) {
          state.initialPendingEvent = _queuedEvent;
          _queuedEvent = null;
        }
        return state;
      },
      child: Consumer<AppState>(
        builder: (context, state, _) {
          return MaterialApp(
            title: 'U-Cek',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(state.dark),
            home: _Root(state: state),
          );
        },
      ),
    );
  }
}

class _Root extends StatelessWidget {
  final AppState state;
  const _Root({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.loading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }
    if (state.firstRun) {
      return BalanceScreen(onDone: (value) => state.completeFirstRun(value));
    }
    return const Shell();
  }
}
