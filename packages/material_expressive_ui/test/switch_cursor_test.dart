import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  testWidgets('a switch shows a click, the arrow while off, on every platform, '
      "as material_ui's Switch", (tester) async {
    var on = false;
    await tester.pumpWidget(
      ExpressiveApp(
        home: StatefulBuilder(
          builder: (context, setState) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExpressiveSwitch(
                  key: const Key('on'),
                  value: on,
                  onChanged: (v) => setState(() => on = v),
                ),
                ExpressiveSwitch(
                  key: const Key('off'),
                  value: on,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    MouseCursor? shown() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

    for (final platform in [TargetPlatform.macOS, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = platform;
      await mouse.moveTo(tester.getCenter(find.byKey(const Key('on'))));
      await tester.pump();
      expect(shown(), SystemMouseCursors.click, reason: '$platform');
      await mouse.moveTo(tester.getCenter(find.byKey(const Key('off'))));
      await tester.pump();
      expect(shown(), SystemMouseCursors.basic, reason: '$platform');
      await mouse.moveTo(Offset.zero);
      await tester.pump();
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
