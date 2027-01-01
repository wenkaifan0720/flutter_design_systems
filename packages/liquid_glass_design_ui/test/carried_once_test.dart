import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A thing with a menu that a finger carries off is there once, also where the finger goes on before the menu is open.
void main() {
  SceneBinding.instance;
  const size = Size(834, 600), mark = Color(0xFF00C000);

  Widget thing(String item) => SizedBox(
    height: 60,
    child: Row(
      children: [
        if (item == 'Paper')
          const SizedBox.square(dimension: 30, child: ColoredBox(color: mark)),
        Text(item),
      ],
    ),
  );

  List<GlassMenuItem> rows() => [
    GlassMenuItem(label: 'Rename', onPressed: () {}),
  ];

  final things = <String, WidgetBuilder>{
    'a card of a board': (_) => GlassBoard<String>(
      columns: const [
        RawBoardColumn(id: 'a', label: 'To do', items: ['Paper', 'Ink']),
        RawBoardColumn(id: 'b', label: 'Doing', items: ['Type']),
      ],
      labelOf: (item) => item,
      itemBuilder: (_, item) => thing(item),
      onMove: (_) {},
      menuOf: (_) => rows(),
    ),
    'a GlassDraggable': (_) => Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 240,
        child: GlassContextMenu(
          items: rows(),
          child: GlassDraggable<String>(data: 'Paper', child: thing('Paper')),
        ),
      ),
    ),
    'a row of a GlassReorderableSection': (_) =>
        GlassReorderableSection<String>(
          items: const ['Paper', 'Ink', 'Type'],
          labelOf: (item) => item,
          onReorder: (_, _) {},
          itemBuilder: (_, item, grabber) => GlassContextMenu(
            key: ValueKey(item),
            items: rows(),
            child: GlassListRow(title: thing(item), trailing: grabber),
          ),
        ),
  };

  // How many points have the mark's colour, or a paler one of it.
  int marked(Seen seen) {
    final px = seen.rgba;
    var n = 0;
    for (var i = 0; i < px.length; i += 4) {
      if (px[i + 1] - px[i] > 90 && px[i + 1] - px[i + 2] > 90) n++;
    }
    return n;
  }

  for (final MapEntry(key: name, value: builder) in things.entries) {
    for (final hold in [450, 560, 640, 1000]) {
      testWidgets('$name is there once, carried off after $hold ms', (t) async {
        await ready(t, size: size);
        await t.pumpWidget(
          GlassApp(
            home: Padding(
              padding: const EdgeInsets.all(40),
              child: Builder(builder: builder),
            ),
          ),
        );
        await t.pumpAndSettle();
        final rest = marked(await see(t));
        expect(rest, 900);
        final finger = await t.startGesture(t.getCenter(find.text('Paper')));
        for (var ms = 0; ms < hold; ms += 10) {
          await t.pump(const Duration(milliseconds: 10));
        }
        final seen = <int>[];
        for (var i = 0; i < 30; i++) {
          if (i < 8) await finger.moveBy(const Offset(9, 12));
          seen.add(marked(await see(t)));
        }
        // Lifted it is a little larger, and for some frames the finger hides none of it.
        expect(seen, everyElement(inInclusiveRange(600, 1200)));
        await finger.up();
        await t.pumpAndSettle();
      });
    }
  }
}
