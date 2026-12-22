import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;

import 'scene.dart';

// How much of the page is captured and blurred again when something on it changes.
void main() {
  SceneBinding.instance;

  Future<({int captures, int blurs})> during(
    WidgetTester t,
    Future<void> Function() act,
  ) async {
    final captures = PageLayer.captures, blurs = PageLayer.blurs;
    await act();
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    return (
      captures: PageLayer.captures - captures,
      blurs: PageLayer.blurs - blurs,
    );
  }

  testWidgets(
    'cards with headings between them are captured one by one, each no larger than it needs',
    (t) async {
      await ready(t);
      final sizes = <Size>[];
      Widget cards({required bool headings}) => stage(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (headings) Text('Heading $i'),
              const Glass(child: SizedBox(width: 180, height: 60)),
              const SizedBox(height: 10),
            ],
          ],
        ),
      );
      Future<void> shown(Widget page) async {
        await t.pumpWidget(page);
        await t.pumpAndSettle();
        final layer = t.layers.whereType<PageLayer>().single;
        sizes
          ..clear()
          ..addAll(layer.captured.map((r) => r.size));
      }

      await shown(cards(headings: false));
      expect(sizes, hasLength(1), reason: 'without headings all share one');
      final all = sizes.single;
      await shown(cards(headings: true));
      expect(sizes, hasLength(4));
      for (final one in sizes) {
        expect(one.height, lessThan(all.height));
      }
    },
  );

  Widget page(Widget part) => stage(
    Stack(
      children: [
        Positioned(left: 30, top: 40, child: part),
        for (final top in [200.0, 280.0])
          Positioned(
            left: 20,
            top: top,
            width: 300,
            height: 48,
            child: const Glass(child: SizedBox.expand()),
          ),
      ],
    ),
  );

  testWidgets('a press on a button leaves the rest of the page alone', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      page(GlassButton(onPressed: () {}, child: const Text('Save'))),
    );
    await t.pumpAndSettle();
    final done = await during(t, () async {
      final finger = await t.startGesture(t.getCenter(find.text('Save')));
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
    });
    // Before each pane was painted by itself: two for each of some fifty frames.
    expect(done.captures, lessThan(6));
  });

  testWidgets('a menu that opens captures the page only where it grows', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      GlassApp(
        home: page(
          GlassMenuPicker<int>(
            value: 1,
            options: const [1, 2, 3],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final done = await during(
      t,
      () => t.tap(find.byType(GlassMenuPicker<int>)),
    );
    // It grows over some forty frames. Its own place in the layers isn't a change of the page.
    expect(done.captures, lessThan(16));
  });

  testWidgets('a layer kept from the frame before is no change of the page', (
    t,
  ) async {
    await ready(t);
    final colour = ValueNotifier(const Color(0xFF335577));
    await t.pumpWidget(
      stage(
        Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: ValueListenableBuilder(
                  valueListenable: colour,
                  builder: (context, c, _) => ColoredBox(color: c),
                ),
              ),
            ),
            const Positioned(
              left: 30,
              top: 40,
              child: Glass(child: SizedBox(width: 180, height: 60)),
            ),
            const Positioned(right: 0, bottom: 0, child: _Blink()),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    final done = await during(t, () async {
      colour.value = const Color(0xFF775533);
      await t.pump();
      for (var i = 0; i < 3; i++) {
        t.state<_BlinkState>(find.byType(_Blink)).blink();
        await t.pump(const Duration(milliseconds: 16));
      }
    });
    expect(done.captures, 1);
  });
}

class _Blink extends StatefulWidget {
  const _Blink();

  @override
  State<_Blink> createState() => _BlinkState();
}

class _BlinkState extends State<_Blink> {
  var _on = false;

  void blink() => setState(() => _on = !_on);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox.square(
      dimension: 4,
      child: ColoredBox(color: Color(_on ? 0xFFFFFFFF : 0xFF000000)),
    ),
  );
}
