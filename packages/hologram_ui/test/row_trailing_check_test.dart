// A control in a list row's trailing slot stands its box on the row's end
// edge, where a switch's track ends; its tap target grows toward the words,
// and a lone checkbox still stands in its target's middle.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

Future<void> _pump(WidgetTester tester, {required bool touch}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    HologramApp(
      // The look's own sizes, for a finger or a pointer.
      home: Builder(
        builder: (context) {
          final kit = RawTapTargets.of(context);
          return RawTapTargetScope(
            targets: RawTapTargets(
              touch: kit.touch,
              pointer: kit.pointer,
              input: touch ? RawInput.touch : RawInput.pointer,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 360,
                child: Column(
                  children: [
                    HologramListRow(
                      title: const Text('Done'),
                      trailing: HologramCheckbox(
                        semanticLabel: 'Done',
                        value: false,
                        onChanged: (_) {},
                      ),
                    ),
                    HologramListRow(
                      title: const Text('Reminder'),
                      trailing: HologramSwitch(
                        semanticLabel: 'Reminder',
                        value: true,
                        onChanged: (_) {},
                      ),
                    ),
                    HologramCheckbox(
                      semanticLabel: 'Alone',
                      value: false,
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadSora);

  for (final touch in [true, false]) {
    testWidgets(
      'the box ends where the switch ends (${touch ? 'touch' : 'pointer'})',
      (tester) async {
        await _pump(tester, touch: touch);
        final boxes = find.byType(HologramCheckIndicator);
        final box = tester.getRect(boxes.first);
        final track = tester.getRect(find.byType(HologramSwitchIndicator));
        expect(box.right, track.right);
        final target = tester.getRect(
          find
              .ancestor(
                of: boxes.first,
                matching: find.byType(RawTapTargetPadding),
              )
              .first,
        );
        expect(target.right, box.right);
        expect(target.width, greaterThanOrEqualTo(box.width));
        // Alone, the box stands in its target's middle.
        final lone = tester.getRect(boxes.last);
        final loneTarget = tester.getRect(
          find
              .ancestor(
                of: boxes.last,
                matching: find.byType(RawTapTargetPadding),
              )
              .first,
        );
        expect(lone.center.dx, closeTo(loneTarget.center.dx, 1));
      },
    );
  }

  testWidgets('right to left, the box ends where the switch ends', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      HologramApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              HologramListRow(
                title: const Text('Done'),
                trailing: HologramCheckbox(
                  semanticLabel: 'Done',
                  value: true,
                  onChanged: (_) {},
                ),
              ),
              HologramListRow(
                title: const Text('Reminder'),
                trailing: HologramSwitch(
                  semanticLabel: 'Reminder',
                  value: true,
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(HologramCheckIndicator)).left,
      tester.getRect(find.byType(HologramSwitchIndicator)).left,
    );
  });
}
