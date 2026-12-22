import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;

import 'scene.dart';

// Glass is captured again only when something that can draw in the part of the page it sees has changed: a caret blinking in a field of
// its own elsewhere on the page leaves it as it is. What changes under it, or near enough to reach into what it sees, as a shadow, is seen.
void main() {
  SceneBinding.instance;
  final on = ValueNotifier(true),
      shade = ValueNotifier(const Color(0x66000000));

  // A caret in a boundary of its own, as a text field's, at [top]; a box at [box] whose shadow reaches up out of its bounds; glass over both.
  Widget page({required double top, double box = 300}) => stage(
    Stack(
      children: [
        Positioned(
          left: 20,
          top: top,
          width: 300,
          height: 40,
          child: RepaintBoundary(child: CustomPaint(painter: _Caret(on))),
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
