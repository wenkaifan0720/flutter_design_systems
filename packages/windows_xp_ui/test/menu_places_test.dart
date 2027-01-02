// Where menus open at the edges of a page.
import 'dart:typed_data';

import 'package:windows_xp_ui/windows_xp_ui.dart';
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

  Widget page(Widget part) => RepaintBoundary(
    key: picture,
    child: ColoredBox(
      color: const Color(0xFF7B9EBD),
      child: app(SizedBox.expand(child: part)),
    ),
  );

  // Without the shadow.
  Rect panel(Rect menu) =>
      Rect.fromLTRB(menu.left, menu.top, menu.right - 4, menu.bottom - 4);

  final entries = [
    WinXpMenuEntry(label: 'Open', onPressed: () {}),
    WinXpMenuEntry(
      label: 'Send to',
      children: [
        WinXpMenuEntry(label: 'Mail', onPressed: () {}),
        WinXpMenuEntry(label: 'Printer', onPressed: () {}),
      ],
    ),
    WinXpMenuEntry(label: 'Delete', onPressed: () {}),
  ];

  for (final (place, corner) in [
    (const Offset(300, 200), Alignment.topLeft),
    (const Offset(300, 590), Alignment.bottomLeft),
    (const Offset(790, 200), Alignment.topRight),
    (const Offset(790, 590), Alignment.bottomRight),
  ]) {
    testWidgets('a context menu has its $corner at the pointer', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(WinXpContextMenu(entries: entries, child: const SizedBox())),
      );
      await tester.tapAt(
        place,
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(corner.withinRect(panel(await drawn(tester))), place);
    }, variant: desktop);
  }
}
