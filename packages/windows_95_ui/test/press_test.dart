// What is held, left and come back to.
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  // Each part with what there is to press in it.
  final parts = <String, (Widget Function(VoidCallback act), Finder)>{
    'a button': (
      (act) => Win95Button(onPressed: act, child: const Text('Print')),
      find.byType(Win95Button),
    ),
    'an icon button': (
      (act) => Win95IconButton(
        icon: const Text('x'),
        semanticLabel: 'Close',
        onPressed: act,
      ),
      find.byType(Win95IconButton),
    ),
    'a tool button': (
      (act) => Win95ToolButton(onPressed: act, child: const Text('Back')),
      find.byType(Win95ToolButton),
    ),
    'a check box': (
      (act) => Win95Checkbox(
        value: false,
        label: const Text('Wrap'),
        onChanged: (_) => act(),
      ),
      find.byType(Win95Checkbox),
    ),
    'a radio button': (
      (act) => Win95Radio<int>(
        value: 1,
        groupValue: 2,
        label: const Text('One'),
        onChanged: (_) => act(),
      ),
      find.byType(Win95Radio<int>),
    ),
    'the box that closes a window': (
      (act) => SizedBox(
        width: 200,
        height: 100,
        child: Win95Window(
          title: const Text('Notes'),
          buttons: [Win95TitleButton.close(onPressed: act)],
          child: const SizedBox(),
        ),
      ),
      find.byType(Win95TitleButton),
    ),
    'the name of a column': (
      (act) => SizedBox(
        width: 200,
        height: 100,
        child: Win95Table<String>(
          columns: [Win95TableColumn(label: 'Name', textOf: (row) => row)],
          rows: const ['A'],
          selected: const {},
          onSelected: null,
          onSort: (_) => act(),
        ),
      ),
      find.text('Name'),
    ),
  };
  for (final MapEntry(key: name, value: (build, finder)) in parts.entries) {
    for (final kind in [
      PointerDeviceKind.mouse,
      // A finger that moves on a table scrolls it.
      if (!name.startsWith('the name')) PointerDeviceKind.touch,
    ]) {
      testWidgets('$name goes up when the ${kind.name} leaves it, and down '
          'again when it comes back', (tester) async {
        var acted = 0;
        final key = GlobalKey();
        Future<Uint8List> look() async {
          await tester.pumpAndSettle();
          final image =
              await (key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = (await tester.runAsync(image.toByteData))!;
          image.dispose();
          return bytes.buffer.asUint8List();
        }

        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: app(
              Padding(
                padding: const EdgeInsets.all(60),
                child: build(() => acted++),
              ),
            ),
          ),
        );
        final inside = tester.getCenter(finder);
        final outside =
            tester.getRect(finder).bottomRight + const Offset(30, 30);
        final pointer = await tester.startGesture(inside, kind: kind);
        final down = await look();
        await pointer.moveTo(outside);
        final up = await look();
        expect(up, isNot(down));
        await pointer.moveTo(inside);
        expect(await look(), down);
        await pointer.up();
        await tester.pumpAndSettle();
        expect(acted, 1);

        // Let go outside, it does nothing.
        final other = await tester.startGesture(inside, kind: kind);
        await tester.pump();
        await other.moveTo(outside);
        await tester.pump();
        await other.up();
        await tester.pumpAndSettle();
        expect(acted, 1);
      }, variant: kind == PointerDeviceKind.mouse ? desktop : phone);
    }
  }

  testWidgets('a held arrow of a number field goes by fives after two seconds, '
      'stands still outside and begins again', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<double?>(
          2027,
          (value, change) => Win95NumberField(value: value, onChanged: change),
        ),
      ),
    );
    final field = tester.getRect(find.byType(Win95NumberField));
    final arrow = Offset(field.right - 9, field.top + 6);
    final pointer = await tester.startGesture(
      arrow,
      kind: PointerDeviceKind.mouse,
    );
    Future<double?> after(int milliseconds) async {
      for (var passed = 0; passed < milliseconds; passed += 10) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      return valueOf<double?>(tester);
    }

    await tester.pump();
    expect(valueOf<double?>(tester), 2028);
    expect(await after(540), 2028);
    expect(await after(10), 2029);
    expect(await after(1430), 2042);
    expect(await after(110), 2045);
    expect(await after(220), 2055);
    await pointer.moveTo(Offset(field.right + 1, arrow.dy));
    expect(await after(1000), 2055);
    await pointer.moveTo(arrow);
    expect(await after(440), 2059);
    await pointer.moveTo(Offset(arrow.dx, field.bottom - 5));
    expect(await after(1000), 2059);
    await pointer.up();
    expect(await after(1000), 2059);
  }, variant: desktop);
}
