// From where menus and lists slide open.
import 'dart:typed_data';

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(800, 600);
  });
  final picture = GlobalKey();

  // Where something is drawn on the page, whose colour is the one in its
  // corner.
  Future<Rect> drawn(WidgetTester tester) async {
    final boundary =
        picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final (data, size) = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData();
      final size = (image.width, image.height);
      image.dispose();
      return (bytes!, size);
    }))!;
    final (width, height) = size;
    final pixels = Uint32List.sublistView(data);
    Rect? area;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (pixels[y * width + x] == pixels[width * height - 1]) continue;
        final here = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
        area = area?.expandToInclude(here) ?? here;
      }
    }
    return area ?? Rect.zero;
  }

  Widget page(Widget part, {TextDirection direction = TextDirection.ltr}) =>
      RepaintBoundary(
        key: picture,
        child: ColoredBox(
          color: const Color(0xFF008080),
          child: Directionality(
            textDirection: direction,
            child: app(SizedBox.expand(child: part)),
          ),
        ),
      );

  Future<(Rect, Rect)> halfAndWhole(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 82));
    final half = await drawn(tester);
    await tester.pumpAndSettle();
    return (half, await drawn(tester));
  }

  final entries = [
    Win95MenuEntry(label: 'Open', onPressed: () {}),
    Win95MenuEntry(
      label: 'Send to',
      children: [
        Win95MenuEntry(label: 'Mail', onPressed: () {}),
        Win95MenuEntry(label: 'Printer', onPressed: () {}),
      ],
    ),
    Win95MenuEntry(label: 'Delete', onPressed: () {}),
  ];

  for (final (place, corner) in [
    (const Offset(300, 200), Alignment.topLeft),
    (const Offset(300, 590), Alignment.bottomLeft),
    (const Offset(790, 200), Alignment.topRight),
    (const Offset(790, 590), Alignment.bottomRight),
  ]) {
    testWidgets('a context menu slides out of the pointer, $corner', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(Win95ContextMenu(entries: entries, child: const SizedBox())),
      );
      await tester.tapAt(
        place,
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      final (half, whole) = await halfAndWhole(tester);
      expect(corner.withinRect(whole), place);
      expect(corner.withinRect(half), place);
      expect(half.width, closeTo(whole.width / 2, 8));
      expect(half.height, closeTo(whole.height / 2, 8));
    }, variant: desktop);
  }

  testWidgets('a submenu slides out of the side of its menu', (tester) async {
    await tester.pumpWidget(
      page(Win95ContextMenu(entries: entries, child: const SizedBox())),
    );
    await tester.tapAt(
      const Offset(300, 200),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final menu = await drawn(tester);
    await tester.tap(find.text('Send to'), kind: PointerDeviceKind.mouse);
    final (half, whole) = await halfAndWhole(tester);
    expect(half.left, menu.left);
    expect(half.bottom, whole.bottom);
    expect(half.right - menu.right, closeTo((whole.right - menu.right) / 2, 8));
  }, variant: desktop);

  testWidgets('a menu of a bar slides out from under its name', (tester) async {
    await tester.pumpWidget(
      page(
        Align(
          alignment: Alignment.topLeft,
          child: Win95MenuBar(
            menus: [Win95MenuEntry(label: 'File', children: entries)],
          ),
        ),
      ),
    );
    final bar = await drawn(tester);
    final mouse = await tester.startGesture(
      tester.getCenter(find.text('File')),
      kind: PointerDeviceKind.mouse,
    );
    final (half, whole) = await halfAndWhole(tester);
    expect(half.right, whole.right);
    expect(
      half.bottom - bar.bottom,
      closeTo((whole.bottom - bar.bottom) / 2, 12),
    );
    await mouse.up();
  }, variant: desktop);
}
