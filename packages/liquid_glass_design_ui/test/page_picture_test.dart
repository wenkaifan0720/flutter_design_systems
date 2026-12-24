import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;

import 'scene.dart';

// An app may take a picture of a part of its page, to share it or for a test. Flutter draws that part anew for it, and keeps what it drew
// for the page's next frames; glass has to see it there as it saw it before.
void main() {
  SceneBinding.instance;
  final part = GlobalKey(), on = ValueNotifier(true);

  Widget box(Color colour) => RepaintBoundary(
    child: SizedBox(
      height: 300,
      width: double.infinity,
      child: ColoredBox(color: colour),
    ),
  );

  final page = stage(
    Stack(
      children: [
        RepaintBoundary(
          key: part,
          child: Column(
            children: [
              box(const Color(0xFFE04040)),
              box(const Color(0xFF3060E0)),
              box(const Color(0xFF30A050)),
              box(const Color(0xFFF0C030)),
            ],
          ),
        ),
        Positioned(
          left: 40,
          top: 20,
          width: 60,
          height: 20,
          child: RepaintBoundary(
            child: ValueListenableBuilder(
              valueListenable: on,
              builder: (context, v, _) =>
                  ColoredBox(color: Color(v ? 0xFF000000 : 0xFFFFFFFF)),
            ),
          ),
        ),
        const Positioned(
          left: 20,
          top: 10,
          width: 300,
          height: 60,
          child: Glass(child: SizedBox.expand()),
        ),
        const Positioned(
          left: 20,
          top: 900,
          width: 300,
          height: 60,
          child: Glass(child: SizedBox.expand()),
        ),
      ],
    ),
    color: const Color(0xFFE0E0E0),
  );

  testWidgets('glass looks the same after a picture of the page under it', (
    t,
  ) async {
    await ready(t, size: const Size(440, 1200));
    await t.pumpWidget(page);
    await t.pumpAndSettle();
    Future<Seen> blinked() async {
      final before = PageLayer.captures;
      on.value = !on.value;
      final seen = await see(t, const Duration(milliseconds: 500));
      expect(PageLayer.captures, greaterThan(before));
      return seen;
    }

    final off = await blinked(), lit = await blinked();
    final boundary =
        part.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    boundary.toImageSync().dispose();
    for (final before in [off, lit, off]) {
      expect((await blinked()).changed(before, by: 0), Rect.zero);
    }
  });
}
