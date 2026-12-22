import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What a sheet's grabber looks like (iOS 27.2): a bar of what lies under it, made darker by 56 levels
// in the light and lighter by 71 in the dark, the same on Apple's glass and on its opaque white.
void main() {
  SceneBinding.instance;
  final bar = find.byWidgetPredicate((w) => w is SizedBox && w.width == 57);

  Widget page({required bool dark}) => MediaQuery(
    data: MediaQueryData(
      size: const Size(440, 956),
      padding: const EdgeInsets.only(top: 62, bottom: 34),
      platformBrightness: dark ? Brightness.dark : Brightness.light,
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(
          child: GlassSheet(
            open: true,
            onOpenChanged: (_) {},
            heights: const [.5, 1],
            content: (context) => const SizedBox.expand(),
            child: ColoredBox(
              color: dark ? const Color(0xFF1C2B47) : const Color(0xFF2E4A7A),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> show(WidgetTester t, {required bool dark}) async {
    await ready(t, size: const Size(440, 956));
    await t.pumpWidget(page(dark: dark));
    await t.pumpAndSettle();
  }

  testWidgets(
    'its bar is what lies under it made darker by 56 levels, and lighter by 71 in the dark',
    (t) async {
      for (final (dark, by) in [(false, -56), (true, 71)]) {
        await show(t, dark: dark);
        final place = t.getRect(bar), seen = await see(t);
        final inside = seen.colour(place.center),
            beside = seen.colour(place.center + const Offset(40, 0));
        for (var c = 0; c < 3; c++) {
          expect(
            inside[c] - beside[c],
            closeTo(by, 3),
            reason: 'dark $dark, channel $c: $inside against $beside',
          );
        }
        await t.pumpWidget(const SizedBox());
      }
    },
  );
}
