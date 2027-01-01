import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A plain list, a table and rows that change places on one page, by the mouse and the keys, with a Mac's sizes and an iPad's: what each does,
// side by side.
void main() {
  SceneBinding.instance;

  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(1100, 800));
    final told = <String>[], scroll = ScrollController();
    addTearDown(scroll.dispose);
    var chosen = 1;
    final order = ['Cut', 'Glue', 'Sand', 'Paint'];
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: StatefulBuilder(
          builder: (context, set) => Row(
            children: [
              Expanded(
                child: GlassList(
                  style: GlassListStyle.plain,
                  controller: scroll,
                  children: [
                    for (final part in ['A', 'B', 'C'])
                      GlassListSection(
                        header: Text('Part $part'),
                        children: [
                          for (var i = 0; i < 12; i++)
                            GlassListRow(
                              title: Text('$part$i'),
                              onTap: () => told.add('open $part$i'),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              Expanded(
                child: GlassTable(
                  columns: const [
                    GlassTableColumn(label: Text('Name')),
                    GlassTableColumn(label: Text('Size'), width: 90),
                  ],
                  rows: [
                    for (var i = 0; i < 4; i++)
                      GlassTableRow(
                        cells: [Text('File $i'), Text('$i KB')],
                        selected: chosen == i,
                        onSelectChanged: (_) => set(() => chosen = i),
                        onActivate: () => told.add('open file $i'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    GlassReorderableSection<String>(
                      items: order,
                      labelOf: (step) => step,
                      itemBuilder: (context, step, grabber) =>
                          GlassListRow(title: Text(step), trailing: grabber),
                      onReorder: (from, to) =>
                          set(() => order.insert(to, order.removeAt(from))),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    double top(String words) => t.getTopLeft(find.text(words)).dy;
    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }

    final got = <String, Object?>{};
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 799));
    for (final words in ['A2', 'File 3', 'Sand']) {
      final before = await see(t);
      await mouse.moveTo(t.getCenter(find.text(words)));
      await t.pumpAndSettle();
      got['a pointer on $words changes'] = before.changed(await see(t));
    }

    final head = top('Part A'), next = top('Part B');
    Future<void> click(Offset at) async {
      await mouse.moveTo(at);
      await mouse.down(at);
      await mouse.up();
      await t.pumpAndSettle();
    }

    scroll.jumpTo(200);
    await t.pump();
    got['the heading goes up with the page by'] = head - top('Part A');
    await click(t.getCenter(find.text('A6')));
    await click(t.getCenter(find.text('Part A')));
    got['a click on a row, one on the heading'] = '$told';
    String after(String words) => find.text(words).evaluate().isEmpty
        ? 'gone'
        : (top(words) - head).toStringAsFixed(0);
    final came = <String>[];
    for (final left in [40.0, 20.0, 1.0, 0.0]) {
      scroll.jumpTo(next - head - left);
      await t.pump();
      came.add('${after('Part A')}, ${after('Part B')}');
    }
    got['headings as the next one comes'] = came;

    // Down the list and up again by the keys: no row that has the keyboard lies under a heading.
    FocusManager.instance.primaryFocus!.unfocus();
    await key(LogicalKeyboardKey.tab);
    scroll.jumpTo(1000);
    await t.pump();
    var hidden = 0;
    for (var i = 0; i < 40; i++) {
      await key(
        i < 20 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp,
      );
      final row = FocusManager.instance.primaryFocus!.rect,
          foot = ['A', 'B']
              .map((part) => find.text('Part $part'))
              .where((part) => part.evaluate().isNotEmpty)
              .map((part) => t.getRect(part))
              .where((part) => part.top <= head + .5)
              .fold(0.0, (foot, part) => part.bottom);
      if (row.top < foot - 1) hidden++;
    }
    got['rows by the keys under a heading'] = hidden;

    told.clear();
    await mouse.down(t.getCenter(find.text('File 2')));
    await mouse.up();
    await t.pumpAndSettle();
    await key(LogicalKeyboardKey.arrowDown);
    got['a click in the table and Down'] = chosen;
    await key(LogicalKeyboardKey.enter);
    got['Return'] = '$told';

    await mouse.moveTo(t.getCenter(find.text('Cut')));
    await mouse.down(t.getCenter(find.text('Cut')));
    for (var i = 0; i < 12; i++) {
      await mouse.moveBy(const Offset(0, 8));
      await t.pump(const Duration(milliseconds: 16));
    }
    await mouse.up();
    await t.pumpAndSettle();
    got['a row dragged by 96'] = '$order';
    return got;
  }

  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      'a pointer on A2 changes': Rect.zero,
      'a pointer on File 3 changes': Rect.zero,
      'a pointer on Sand changes': Rect.zero,
      'the heading goes up with the page by': 0.0,
      'a click on a row, one on the heading': '[open A6]',
      // It goes in under the one that stands, and stands itself as that one's rows are gone.
      'headings as the next one comes': ['0, 40', '0, 20', '0, 1', 'gone, 0'],
      'rows by the keys under a heading': 0,
      'a click in the table and Down': 3,
      'Return': '[open file 3]',
      'a row dragged by 96': '[Glue, Sand, Paint, Cut]',
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      'a pointer on A2 changes': Rect.zero,
      'a pointer on File 3 changes': Rect.zero,
      'a pointer on Sand changes': Rect.zero,
      // Without a bar.
      'the heading goes up with the page by': 200.0,
      'a click on a row, one on the heading': '[open A6]',
      'headings as the next one comes': [
        '-646, 40',
        '-666, 20',
        '-685, 1',
        'gone, 0',
      ],
      'rows by the keys under a heading': 0,
      'a click in the table and Down': 3,
      'Return': '[open file 3]',
      'a row dragged by 96': '[Glue, Sand, Cut, Paint]',
    }),
  );
}
