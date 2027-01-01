import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A GlassList on a sheet, as Apple's Form in one (iPhone Air simulator, iOS 27.2): on a grouped sheet it has no ground of its own, so that
// the sheet's glass shows between the cards at half height, and its grey at the full height, which in the dark is not the page's black.
void main() {
  SceneBinding.instance;
  const size = Size(402, 874);

  // Between the bar and the list, and between two cards.
  Future<(List<int>, List<int>)> show(
    WidgetTester t, {
    required double height,
    required Brightness brightness,
    bool grouped = true,
  }) async {
    await ready(t, size: size);
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.iOS,
        child: stage(
          brightness: brightness,
          Overlay.wrap(
            child: GlassSheet(
              open: true,
              onOpenChanged: (_) {},
              heights: [height],
              grouped: grouped,
              brightness: brightness,
              content: (_) => Column(
                children: [
                  const SizedBox(key: Key('bar'), height: 60),
                  Expanded(
                    child: GlassList(
                      padding: EdgeInsets.zero,
                      brightness: brightness,
                      children: const [SizedBox(height: 40)],
                    ),
                  ),
                ],
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 90; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final seen = await see(t), line = t.getRect(find.byType(GlassList)).top;
    return (
      seen.colour(Offset(size.width / 2, line - 12)),
      seen.colour(Offset(size.width / 2, line + 12)),
    );
  }

  for (final brightness in Brightness.values) {
    for (final height in [.5, 1.0]) {
      testWidgets(
        'on a grouped sheet of $height the ground is the sheet\'s, ${brightness.name}',
        (t) async {
          final (bar, list) = await show(
            t,
            height: height,
            brightness: brightness,
          );
          for (var i = 0; i < 3; i++) {
            expect(list[i], closeTo(bar[i], 2), reason: '$bar $list');
          }
        },
      );
    }
  }

  testWidgets("on another sheet it is the sheet's grey in the dark", (t) async {
    final (_, list) = await show(
      t,
      height: 1,
      brightness: Brightness.dark,
      grouped: false,
    );
    expect(list, [0x1C, 0x1C, 0x1E]);
  });
}
