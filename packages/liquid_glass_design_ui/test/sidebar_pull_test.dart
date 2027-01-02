import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A press on a place of a sidebar or on a row of the column beside it, pulled along: as on a list's row it counts where it is let go on the
// same row (an iPad's sidebar, iPadOS 27.2: pulled 240 points sideways the place under the finger was chosen).
void main() {
  Future<List<Object>> show(WidgetTester t, {bool tabs = false}) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1194, 834);
    addTearDown(t.view.reset);
    final chosen = <Object>[];
    final sections = [
      GlassSidebarSection(
        items: [
          for (var i = 0; i < 30; i++)
            GlassSidebarItem(
              value: i,
              icon: const SizedBox(),
              label: Text('Place $i'),
            ),
        ],
      ),
    ];
    final list = GlassColumnList<String>(
      value: 'none',
      onChanged: chosen.add,
      items: [
        for (var i = 0; i < 30; i++)
          GlassColumnItem(value: 'mail $i', title: Text('Mail $i')),
      ],
    );
    await t.pumpWidget(
      GlassApp(
        home: tabs
            ? GlassSplitView.tabs(
                columns: GlassSplitColumns.all,
                sidebar: GlassSidebar<int>.tabs(
                  value: 0,
                  onChanged: chosen.add,
                  sections: sections,
                ),
                detail: list,
              )
            : GlassSplitView(
                columns: GlassSplitColumns.all,
                sidebar: GlassSidebar<int>(
                  value: 0,
                  onChanged: chosen.add,
                  sections: sections,
                ),
                content: list,
                detail: const SizedBox(),
              ),
      ),
    );
    await t.pumpAndSettle();
    return chosen;
  }

  Future<void> pull(
    WidgetTester t,
    String from,
    Offset by, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    final finger = await t.startGesture(
      t.getCenter(find.text(from)),
      kind: kind,
    );
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(by / 10);
      await t.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await t.pumpAndSettle();
    if (kind == PointerDeviceKind.mouse) await finger.removePointer();
  }

  testWidgets('pulled sideways on its row it still chooses it', (t) async {
    for (final tabs in [false, true]) {
      final chosen = await show(t, tabs: tabs);
      await pull(t, 'Place 3', const Offset(90, 4));
      expect(chosen, [3]);
      if (!tabs) {
        await pull(t, 'Mail 2', const Offset(120, -4));
        expect(chosen, [3, 'mail 2']);
      }
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('let go past its edge it chooses nothing', (t) async {
    final chosen = await show(t);
    await pull(t, 'Place 3', const Offset(700, 4));
    await pull(t, 'Mail 2', const Offset(-420, 0));
    expect(chosen, isEmpty);
  });

  testWidgets('pulled up or down the list scrolls and nothing is chosen', (
    t,
  ) async {
    final chosen = await show(t);
    final before = t.getTopLeft(find.text('Place 5')).dy;
    await pull(t, 'Place 5', const Offset(6, -90));
    expect(t.getTopLeft(find.text('Place 5')).dy, lessThan(before - 50));
    expect(chosen, isEmpty);
  });

  testWidgets('a mouse is heard the same way', (t) async {
    final chosen = await show(t);
    await pull(
      t,
      'Place 3',
      const Offset(60, 2),
      kind: PointerDeviceKind.mouse,
    );
    await pull(
      t,
      'Place 4',
      const Offset(0, 70),
      kind: PointerDeviceKind.mouse,
    );
    expect(chosen, [3]);
  });
}
