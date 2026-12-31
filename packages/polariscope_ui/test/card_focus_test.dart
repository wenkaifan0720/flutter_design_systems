// A card that an app presses as a whole shows that the keyboard is on it: the tint
// slides over its plate, as over a key.
@Tags(['alone'])
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/program.dart';

import 'support.dart';

void main() {
  setUpAll(() async {
    programAsset = 'shaders/polariscope.frag';
    await warmUpPolariscope();
    expect(PolariscopeMaterial.isLoaded, isTrue);
  });

  for (final light in [false, true]) {
    testWidgets('the focus tints a card, ${light ? 'light' : 'dark'}', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      // How much bluer than red the card is, over all of it, 0 to 255.
      Future<double> blue({required bool focused}) async {
        await tester.pumpWidget(
          host(
            day: light,
            reduce: true,
            RepaintBoundary(
              key: const Key('card'),
              child: PolariscopeCard(
                focused: focused,
                child: const SizedBox(width: 240, height: 100),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bytes = (await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const Key('card')),
              )
              .toImage();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!.buffer.asUint8List();
        }))!;
        var sum = 0;
        for (var i = 0; i < bytes.length; i += 4) {
          sum += bytes[i + 2] - bytes[i];
        }
        return sum * 4 / bytes.length;
      }

      final rest = await blue(focused: false);
      expect(await blue(focused: true), greaterThan(rest + 20));
    });
  }
}
