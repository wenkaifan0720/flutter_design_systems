import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A place of an iPad's sidebar under a press, beside UIKit's sidebar list (iPadOS 27.2, 60 frames a second): its words and its sign show .31
// of themselves from the first frame on, by a click and by a finger, and so does the capsule of the chosen one.
void main() {
  SceneBinding.instance;
  var value = 0;

  Future<void> show(
    WidgetTester t, {
    TargetPlatform platform = TargetPlatform.iOS,
    Size size = const Size(834, 1210),
  }) async {
    value = 0;
    await ready(t, size: size);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: GlassApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              height: 400,
              child: StatefulBuilder(
                builder: (context, set) => GlassSidebar<int>(
                  sections: [
                    GlassSidebarSection(
                      items: [
                        for (final (i, name) in [
                          'Field guide',
                          'Trail signs',
                          'Open studio',
                        ].indexed)
                          GlassSidebarItem(
                            value: i,
                            icon: const SizedBox.square(dimension: 20),
                            label: Text(name),
                          ),
                      ],
                    ),
                  ],
                  value: value,
                  onChanged: (next) => set(() => value = next),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // How much darker than the ground beside them the darkest of a place's words is.
  double words(Seen seen, Rect at) {
    var least = 255.0;
    for (var y = at.top; y < at.bottom; y++) {
      for (var x = at.left; x < at.right; x++) {
        final now = seen.at(Offset(x, y));
        if (now < least) least = now;
      }
    }
    return seen.at(Offset(at.right + 12, at.center.dy)) - least;
  }

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('pressed it is faint at once, let go whole again, by '
        '${kind.name}', (t) async {
      await show(t);
      final at = t.getRect(find.text('Trail signs')),
          rest = words(await see(t), at);
      final hand = await t.startGesture(at.center, kind: kind);
      // A finger in a list waits to see whether it scrolls.
      if (kind == PointerDeviceKind.touch) {
        await t.pump(const Duration(milliseconds: 110));
      }
      expect(
        words(await see(t), at) / rest,
        moreOrLessEquals(.3, epsilon: .05),
      );
      await t.pump(const Duration(milliseconds: 400));
      expect(
        words(await see(t), at) / rest,
        moreOrLessEquals(.3, epsilon: .05),
      );
      expect(value, 0);
      await hand.moveBy(const Offset(200, 200));
      await t.pumpAndSettle();
      expect(words(await see(t), at), moreOrLessEquals(rest, epsilon: 1));
      await hand.up();
      await t.pumpAndSettle();
      expect(value, 0);
      await t.tapAt(at.center, kind: kind);
      await t.pumpAndSettle();
      expect(value, 1);
    });
  }

  testWidgets("the chosen one's capsule goes with its words", (t) async {
    await show(t);
    final name = t.getRect(find.text('Field guide')),
        // On the capsule, before the words.
        at = Offset(
          name.left - 6,
          name.center.dy,
        ),
        beside = Offset(at.dx, t.getCenter(find.text('Trail signs')).dy);
    final before = await see(t);
    final hand = await t.startGesture(at, kind: PointerDeviceKind.mouse);
    final held = await see(t);
    final ground = before.at(beside);
    expect(
      (held.at(at) - ground) / (before.at(at) - ground),
      moreOrLessEquals(.3, epsilon: .05),
    );
    await hand.up();
    await t.pumpAndSettle();
    expect((await see(t)).at(at), moreOrLessEquals(before.at(at), epsilon: 1));
  });

  testWidgets("a Mac's and a phone's show nothing", (t) async {
    for (final (platform, size) in [
      (TargetPlatform.macOS, const Size(1280, 800)),
      (TargetPlatform.iOS, const Size(402, 874)),
    ]) {
      await show(t, platform: platform, size: size);
      final at = t.getCenter(find.text('Trail signs'));
      final before = await see(t);
      final hand = await t.startGesture(at, kind: PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 200));
      expect((await see(t)).changed(before, by: 2), Rect.zero);
      await hand.up();
      await t.pumpAndSettle();
    }
  });
}
