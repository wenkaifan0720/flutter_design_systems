@Tags(['alone'])
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/program.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

void main() {
  setUpAll(() async {
    programAsset = 'shaders/polariscope.frag';
    await warmUpPolariscope();
    expect(PolariscopeMaterial.isLoaded, isTrue);
  });

  // Where the resting plastic is clear the tint once had nothing to scale, and
  // a wide part was tinted in one half and not in the other.
  for (final light in [false, true]) {
    testWidgets('focus tints clear plastic too, ${light ? 'light' : 'dark'}', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1200, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // A phone, the tests' own platform, shows no focus before a key is pressed.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      Future<Uint8List> drawn({required bool focused}) async {
        await tester.pumpWidget(
          host(
            day: light,
            reduce: true,
            RepaintBoundary(
              key: const Key('part'),
              child: Builder(
                builder: (context) => Moulding(
                  mould: Mould(
                    ground: PolariscopeTheme.of(context).colors.plate,
                    radius: 12,
                    plate: true,
                  ),
                  focused: focused,
                  child: const SizedBox(width: 1000, height: 600),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return (await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const Key('part')),
              )
              .toImage();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!.buffer.asUint8List();
        }))!;
      }

      final rest = await drawn(focused: false);
      final tinted = await drawn(focused: true);
      var same = 0;
      final seen = <int>{};
      for (var y = 40; y < 560; y += 20) {
        for (var x = 40; x < 960; x += 20) {
          final at = (y * 1000 + x) * 4;
          seen.add(rest[at] << 16 | rest[at + 1] << 8 | rest[at + 2]);
          if (rest[at] == tinted[at] &&
              rest[at + 1] == tinted[at + 1] &&
              rest[at + 2] == tinted[at + 2]) {
            same++;
          }
        }
      }
      expect(seen.length, greaterThan(20), reason: 'the plate is drawn');
      expect(same, 0, reason: 'spots of the face without the tint');
    });
  }
}
