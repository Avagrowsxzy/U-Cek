import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ucek/theme/palette.dart';
import 'package:ucek/widgets/common.dart';

void main() {
  testWidgets('bottom navigation mounts outside a Positioned parent', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(false),
        home: Scaffold(
          body: Stack(
            children: [
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(19, 0, 19, 12),
                    child: BottomNav(index: 0, onTap: (_) {}, onAdd: () {}),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(Positioned), findsNothing);
  });
}
