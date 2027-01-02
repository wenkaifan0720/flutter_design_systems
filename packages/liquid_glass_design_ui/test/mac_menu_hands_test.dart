import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A menu with a Mac's sizes under a mouse and the keys, as AppKit's own did in a window in front (macOS 26.7): when a submenu comes, where the
// keys stop, what closes all of it, and what a press does that lets go somewhere else.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  Future<void> page(WidgetTester t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 600);
    addTearDown(t.view.reset);
    GlassMenuItem act(String label) =>
        GlassMenuItem(label: label, onPressed: () => chosen.add(label));
    await t.pumpWidget(
      GlassApp(
        device: GlassDevice.desktop,
        home: Align(
          alignment: Alignment.topLeft,
          child: GlassMenu(
            semanticLabel: 'File',
            items: [
              act('New'),
              act('Open'),
              GlassMenuItem.submenu(
                label: 'Export',
                items: [act('As text'), act('As a picture')],
              ),
              act('Print'),
            ],
            child: const SizedBox(width: 60, height: 24, child: Text('File')),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  bool shows(String label) => find.text(label).evaluate().isNotEmpty;

  Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(key);
    await t.pumpAndSettle();
  }

  // Opened by Space on its button, with its first row marked.
  Future<void> byKeys(WidgetTester t) async {
    await page(t);
    await key(t, LogicalKeyboardKey.tab);
    await key(t, LogicalKeyboardKey.space);
    expect(shows('Print'), isTrue);
  }

  Future<TestGesture> mouseOver(WidgetTester t, String label) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: t.getCenter(find.text(label)));
    addTearDown(mouse.removePointer);
    await t.pump();
    return mouse;
  }

  testWidgets('a submenu comes a quarter of a second after its row is lit', (
    t,
  ) async {
    await byKeys(t);
    final mouse = await mouseOver(t, 'Open');
    // On the way down past it: nothing.
    await mouse.moveTo(t.getCenter(find.text('Export')));
    await t.pump(const Duration(milliseconds: 200));
    await mouse.moveTo(t.getCenter(find.text('Print')));
    await t.pump(const Duration(milliseconds: 400));
    expect(shows('As text'), isFalse);
    // Rested on, also with a small move meanwhile.
    await mouse.moveTo(t.getCenter(find.text('Export')));
    await t.pump(const Duration(milliseconds: 200));
    await mouse.moveBy(const Offset(3, 0));
    await t.pump(const Duration(milliseconds: 40));
    expect(shows('As text'), isFalse);
    await t.pump(const Duration(milliseconds: 20));
    expect(shows('As text'), isTrue);
    // Off its row it goes at once.
    await mouse.moveTo(t.getCenter(find.text('Open')));
    await t.pump();
    expect(shows('As text'), isFalse);
  });

  testWidgets('a click on its row opens a submenu at once', (t) async {
    await byKeys(t);
    await t.tap(find.text('Export'), kind: PointerDeviceKind.mouse);
    await t.pump();
    expect(shows('As text'), isTrue);
    expect(chosen, isEmpty);
  });

  testWidgets('Escape in a submenu closes all of the menu', (t) async {
    await byKeys(t);
    await key(t, LogicalKeyboardKey.keyE);
    await key(t, LogicalKeyboardKey.arrowRight);
    expect(shows('As text'), isTrue);
    await key(t, LogicalKeyboardKey.escape);
    expect(shows('As text') || shows('Print'), isFalse);
  });

  for (final (keys, row) in [
    (const [LogicalKeyboardKey.end, LogicalKeyboardKey.arrowDown], 'Print'),
    (const [LogicalKeyboardKey.home, LogicalKeyboardKey.arrowUp], 'New'),
    (const [LogicalKeyboardKey.pageDown], 'Print'),
    (const [LogicalKeyboardKey.end, LogicalKeyboardKey.pageUp], 'New'),
  ]) {
    testWidgets(
      '${keys.map((k) => k.keyLabel).join(', ')}, then Return: $row',
      (t) async {
        await byKeys(t);
        for (final k in keys) {
          await key(t, k);
        }
        await key(t, LogicalKeyboardKey.enter);
        expect(chosen, [row]);
      },
    );
  }

  testWidgets('pressed on a row and let go on another, that one is chosen', (
    t,
  ) async {
    await byKeys(t);
    final press = await t.startGesture(
      t.getCenter(find.text('New')),
      kind: PointerDeviceKind.mouse,
    );
    await press.moveTo(t.getCenter(find.text('Open')));
    await t.pump();
    await press.up();
    await t.pumpAndSettle();
    expect(chosen, ['Open']);
    expect(shows('Print'), isFalse);
  });

  testWidgets('pressed on a row and let go beside the menu, it closes', (
    t,
  ) async {
    await byKeys(t);
    final press = await t.startGesture(
      t.getCenter(find.text('New')),
      kind: PointerDeviceKind.mouse,
    );
    await press.moveTo(const Offset(600, 500));
    await t.pump();
    await press.up();
    await t.pumpAndSettle();
    expect(chosen, isEmpty);
    expect(shows('Print'), isFalse);
  });
}
