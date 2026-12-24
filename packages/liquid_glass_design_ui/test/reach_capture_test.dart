import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;

import 'scene.dart';

// Glass is captured again only when something that can draw in the part of the page it sees has changed: a caret blinking in a field of
// its own elsewhere on the page leaves it as it is. What changes under it, or near enough to reach into what it sees, as a shadow, is seen.
// A blur of what lies under it, as under a navigation bar, changes nothing in that.
void main() {
  SceneBinding.instance;
  final on = ValueNotifier(true),
      shade = ValueNotifier(const Color(0x66000000));

  // A caret in a boundary of its own, as a text field's, at [top]; a box at [box] whose shadow reaches up out of its bounds; what lies
  // in [blur] blurred; glass over it all.
  // With [panel] the caret stands on a blurred panel, which is drawn again with it.
  Widget page({
    required double top,
    double box = 300,
    Rect? blur,
    bool panel = false,
  }) => stage(
    Stack(
      children: [
        Positioned(
          left: 20,
          top: top,
          width: 300,
          height: 40,
          child: RepaintBoundary(
            child: panel
                ? ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: CustomPaint(
                        painter: _Caret(on),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  )
                : CustomPaint(painter: _Caret(on)),
          ),
        ),
        Positioned(
          left: 40,
          top: box,
          width: 200,
          height: 60,
          child: RepaintBoundary(
            child: ValueListenableBuilder(
              valueListenable: shade,
              builder: (context, c, _) => DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  boxShadow: [
                    BoxShadow(
                      color: c,
                      blurRadius: 16,
                      offset: const Offset(0, -30),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (blur != null)
          Positioned.fromRect(
            rect: blur,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        const Positioned(
          left: 20,
          top: 60,
          width: 300,
          height: 60,
          child: Glass(child: SizedBox.expand()),
        ),
      ],
    ),
    color: const Color(0xFFE0E0E0),
  );

  Future<int> captures(WidgetTester t, void Function() change) async {
    final before = PageLayer.captures;
    for (var i = 0; i < 4; i++) {
      change();
      await t.pump(const Duration(milliseconds: 500));
    }
    return PageLayer.captures - before;
  }

  testWidgets('a caret blinking away from the glass leaves it as it is', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(page(top: 380));
    await t.pumpAndSettle();
    expect(await captures(t, () => on.value = !on.value), 0);
  });

  testWidgets('a caret blinking under the glass is seen', (t) async {
    await ready(t);
    await t.pumpWidget(page(top: 70));
    await t.pumpAndSettle();
    expect(await captures(t, () => on.value = !on.value), 4);
  });

  testWidgets(
    'a shadow that reaches into what the glass sees from a box outside it is seen',
    (t) async {
      await ready(t);
      await t.pumpWidget(page(top: 380, box: 160));
      await t.pumpAndSettle();
      expect(
        await captures(
          t,
          () => shade.value = shade.value == const Color(0x66000000)
              ? const Color(0x66FF0000)
              : const Color(0x66000000),
        ),
        4,
      );
    },
  );

  for (final (where, blur) in const [
    ('', null),
    (' with a blur under it', Rect.fromLTWH(0, 0, 360, 130)),
  ]) {
    testWidgets(
      'a caret blinking on a blurred panel away from the glass leaves it as it is$where',
      (t) async {
        await ready(t);
        await t.pumpWidget(page(top: 350, blur: blur, panel: true));
        await t.pumpAndSettle();
        expect(await captures(t, () => on.value = !on.value), 0);
      },
    );
  }

  testWidgets('a caret blinking on a blurred panel under the glass is seen', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(page(top: 70, panel: true));
    await t.pumpAndSettle();
    expect(await captures(t, () => on.value = !on.value), 4);
  });

  testWidgets('a caret under a blur under the glass is seen', (t) async {
    await ready(t);
    await t.pumpWidget(
      page(top: 70, blur: const Rect.fromLTWH(0, 0, 360, 130)),
    );
    await t.pumpAndSettle();
    expect(await captures(t, () => on.value = !on.value), 4);
  });

  testWidgets('a blur that comes under the glass, or goes, is seen', (t) async {
    await ready(t);
    await t.pumpWidget(page(top: 380));
    await t.pumpAndSettle();
    for (final blur in [const Rect.fromLTWH(0, 0, 360, 130), null]) {
      final before = PageLayer.captures;
      await t.pumpWidget(page(top: 380, blur: blur));
      await t.pumpAndSettle();
      expect(PageLayer.captures, before + 1);
    }
  });

  testWidgets(
    'what changes near a blur under the glass, but not in what the glass sees, changes nothing in the glass',
    (t) async {
      await ready(t);
      // From the box to what the glass sees is less than the blur's reach.
      Widget near() =>
          page(top: 380, box: 235, blur: const Rect.fromLTWH(0, 0, 360, 300));
      await t.pumpWidget(near());
      await t.pumpAndSettle();
      final before = PageLayer.captures;
      shade.value = const Color(0x66FF0000);
      await t.pumpAndSettle();
      expect(PageLayer.captures, before);
      final kept = await see(t);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(near());
      await t.pumpAndSettle();
      expect(PageLayer.captures, before + 1);
      expect(kept.rgba, (await see(t)).rgba);
      shade.value = const Color(0x66000000);
    },
  );
}

class _Caret extends CustomPainter {
  _Caret(this.on) : super(repaint: on);
  final ValueNotifier<bool> on;

  @override
  void paint(Canvas canvas, Size size) {
    if (on.value) {
      canvas.drawRect(
        const Rect.fromLTWH(120, 8, 2, 24),
        Paint()..color = const Color(0xFF0088FF),
      );
    }
  }

  @override
  bool shouldRepaint(_Caret old) => false;
}
