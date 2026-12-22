import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A table's arrows, as a Mac's: up and down choose the row before or after, the keyboard goes with the choice and the rows scroll to it.
void main() {
  testWidgets(
    'up and down choose the row before or after and take the keyboard there',
    (t) async {
      t.view
        ..physicalSize = const Size(1000, 500)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      int? chosen;
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: StatefulBuilder(
            builder: (context, setState) => GlassScope(
              child: GlassTable(
                columns: const [
                  GlassTableColumn(label: Text('Place')),
                  GlassTableColumn(label: Text('Nights')),
                ],
                rows: [
                  for (var i = 0; i < 30; i++)
                    GlassTableRow(
                      cells: [Text('Place $i'), Text('$i')],
                      selected: chosen == i,
                      onSelectChanged: (on) =>
                          setState(() => chosen = on ? i : null),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      String? focused() {
        final at = FocusManager.instance.primaryFocus?.context;
        if (at == null) return null;
        for (var i = 0; i < 30; i++) {
          final row = find.ancestor(
            of: find.text('Place $i'),
            matching: find.byWidget(at.widget),
          );
          if (row.evaluate().isNotEmpty) return 'Place $i';
        }
        return null;
      }

      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(focused(), 'Place 0');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(chosen, 0);
      for (final (key, row) in [
        (LogicalKeyboardKey.arrowDown, 1),
        (LogicalKeyboardKey.arrowDown, 2),
        (LogicalKeyboardKey.arrowUp, 1),
      ]) {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        expect(chosen, row, reason: 'chosen after ${key.keyLabel}');
        expect(focused(), 'Place $row', reason: 'the keyboard went with it');
      }
      // Far down, the rows scroll to keep the chosen one in view.
      for (var i = 0; i < 20; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pumpAndSettle();
      }
      expect(chosen, 21);
      final row = t.getRect(find.text('Place 21'));
      expect(row.bottom, lessThanOrEqualTo(500), reason: 'scrolled into view');
      // At the top, up goes nowhere.
      for (var i = 0; i < 25; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pumpAndSettle();
      }
      expect(chosen, 0);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
