import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Glass that points at a glass button with its tail ends just where the button starts, and the button still springs back from the press that
// brought it up. Once it has opened, nothing on it changes any more.
void main() {
  SceneBinding.instance;

  // Stripes, so that what the glass bends shows, and a button that fills its box.
  Widget page(Widget child) => stage(
    Overlay.wrap(
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < 22; i++)
                  Expanded(
                    child: ColoredBox(
                      color: i.isEven
                          ? const Color(0xFFB03040)
                          : const Color(0xFF204060),
                    ),
                  ),
              ],
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    ),
    brightness: Brightness.dark,
  );
  Widget button(VoidCallback onPressed, {Key? key}) => GlassButton(
    key: key,
    onPressed: onPressed,
    child: const SizedBox(height: 32, child: Text('Open')),
  );
  final glass = find.byWidgetPredicate((w) => w is Glass && w.tail != null);

  Future<void> steady(WidgetTester t, Widget child) async {
    await ready(t);
    await t.pumpWidget(page(child));
    await t.pumpAndSettle();
    final finger = await t.startGesture(t.getCenter(find.text('Open')));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await t.pump();
    await t.pump();
    var box = Rect.zero, still = 0;
    Seen? last;
    for (var i = 0; i < 100; i++) {
      final seen = await see(t), now = t.getRect(glass);
      still =
          (now.topLeft - box.topLeft).distance < .02 &&
              (now.bottomRight - box.bottomRight).distance < .02
          ? still + 1
          : 0;
      box = now;
      if (still > 2) {
        var most = 0;
        for (var y = box.top.ceil(); y < box.bottom.floor(); y += 2) {
          for (var x = box.left.ceil(); x < box.right.floor(); x += 4) {
            final at = Offset(x + .5, y + .5);
            most = math.max(most, (seen.at(at) - last!.at(at)).abs().ceil());
          }
        }
        expect(most, lessThan(3), reason: 'levels in frame $i, open at $box');
      }
      last = seen;
    }
    expect(still, greaterThan(40), reason: 'it came to rest');
  }

  testWidgets('a popover doesn\'t flash after it has opened', (t) async {
    var open = false;
    await steady(
      t,
      StatefulBuilder(
        builder: (context, setState) => Center(
          child: GlassPopover(
            open: open,
            onOpenChanged: (on) => setState(() => open = on),
            content: (context) => const SizedBox(width: 200, height: 60),
            child: button(() => setState(() => open = true)),
          ),
        ),
      ),
    );
  });

  testWidgets('a tip of a tour doesn\'t flash after it has opened', (t) async {
    final part = GlobalKey();
    int? step;
    await steady(
      t,
      StatefulBuilder(
        builder: (context, setState) => GlassTour(
          index: step,
          onChanged: (next) => setState(() => step = next),
          steps: [GlassTourStep(target: part, title: 'Your walks')],
          child: Center(
            child: button(() => setState(() => step = 0), key: part),
          ),
        ),
      ),
    );
  });
}
