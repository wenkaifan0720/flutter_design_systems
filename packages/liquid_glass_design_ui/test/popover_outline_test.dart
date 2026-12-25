import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A list on a popover runs past its foot: it ends in the glass's round corners there, not in square ones over the page.
void main() {
  SceneBinding.instance;
  const list = Key('list'), red = Color(0xFFFF0000);

  Widget page({required bool inBar}) {
    final popover = GlassPopover(
      open: true,
      onOpenChanged: (_) {},
      shape: const GlassShape.rounded(34),
      content: (context) => const SizedBox(
        key: list,
        width: 220,
        height: 180,
        child: ColoredBox(color: red),
      ),
      child: GlassButton(onPressed: () {}, child: const Text('Filters')),
    );
    return Overlay.wrap(
      child: inBar
          ? Align(
              alignment: Alignment.topCenter,
              child: GlassNavigationBar(
                title: const Text('Tasks'),
                trailing: [popover],
              ),
            )
          : Center(child: popover),
    );
  }

  for (final inBar in [false, true]) {
    testWidgets(
      'what fills a popover ends in its round corners, ${inBar ? 'grown out of a bar' : 'beside its button'}',
      (t) async {
        await ready(t);
        await t.pumpWidget(stage(page(inBar: inBar)));
        await t.pumpAndSettle();
        final seen = await see(t), r = t.getRect(find.byKey(list));
        bool filled(Offset p) {
          final [red, green, _] = seen.colour(p);
          return red > 180 && green < 90;
        }

        expect(filled(r.center), isTrue);
        expect(filled(r.bottomCenter - const Offset(0, 3)), isTrue);
        for (final (corner, inwards) in [
          (r.topLeft, const Offset(1, 1)),
          (r.topRight, const Offset(-1, 1)),
          (r.bottomLeft, const Offset(1, -1)),
          (r.bottomRight, const Offset(-1, -1)),
        ]) {
          expect(filled(corner + inwards * 5), isFalse, reason: '$corner');
          expect(filled(corner + inwards * 16), isTrue, reason: '$corner');
        }
      },
    );
  }
}
