import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/main.dart';

void main() {
  testWidgets('the keyboard reaches every part, and Photos opens its sheet', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(804, 1748)
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) =>
            const FocusScope(autofocus: true, child: Demo()),
      ),
    );
    // (A browser's first Tab gives the page the keyboard; in a test the scope above takes it.)
    await t.pump(const Duration(seconds: 1));
    final heard = t.ensureSemantics();
    final stops = <String>[];
    for (var i = 0; i < 9; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump(const Duration(milliseconds: 100));
      final node = FocusManager.instance.primaryFocus;
      final widget = node?.context?.widget;
      stops.add(
        widget == null
            ? '${node?.debugLabel}'
            : t
                  .getSemantics(find.byWidget(widget))
                  .getSemanticsData()
                  .label
                  .split('\n')
                  .first,
      );
    }
    expect(stops, [
      'Regular or clear glass',
      'Field notes',
      'Options',
      'Warm light',
      'Dusk',
      'Photos',
      'More',
      'Regular',
      'Light',
    ]);
    heard.dispose();
    await t.tap(find.text('Photos'));
    await t.pumpAndSettle();
    expect(find.text('Three walks, twelve photographs'), findsWidgets);
    expect(find.text('Meadow above the pass'), findsOneWidget);
  });
}
