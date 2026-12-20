// A control at the end of a row that presses (its menu key, a switch) keeps a
// node of its own: a screen reader reaches it apart from the row, and its
// press runs it, not the row.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets("a control at a pressing row's end keeps its own node", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var row = 0;
    var key = 0;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: lacquerPages,
        debugShowCheckedModeBanner: false,
        home: LacquerHost(
          brightness: Brightness.light,
          child: plainPage(
            SizedBox(
              width: 360,
              child: LacquerListTile(
                title: const Text('Proof the map'),
                selected: true,
                onTap: () => row++,
                trailing: LacquerIconButton(
                  icon: const Icon(LucideIcons.ellipsis),
                  semanticLabel: 'Actions',
                  onPressed: () => key++,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Proof the map')),
      isSemantics(label: 'Proof the map', isButton: true),
    );
    tester.semantics.tap(find.semantics.byLabel('Actions'));
    await tester.pumpAndSettle();
    expect((row: row, key: key), (row: 0, key: 1));
    semantics.dispose();
  });
}
