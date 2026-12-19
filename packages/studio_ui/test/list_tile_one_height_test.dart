// Rows of one list stand at one height and end on one edge: a check row's
// box, a toggle row's switch and a chevron all end where the row's content
// ends, for a finger and a pointer. A check row is one target heard as one
// checkbox, and a press on its words ticks it.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

Future<void> _show(
  WidgetTester tester, {
  required RawInput input,
  bool done = false,
  ValueChanged<bool>? onDone,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 800 * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: studioPages,
      builder: (context, app) =>
          StudioHost(brightness: Brightness.light, child: app!),
      home: Builder(
        builder: (context) {
          final kit = RawTapTargets.of(context);
          return RawTapTargetScope(
            targets: RawTapTargets(
              touch: kit.touch,
              pointer: kit.pointer,
              input: input,
            ),
            child: Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      StudioListTile.check(
                        title: const Text('Done'),
                        value: done,
                        onChanged: onDone ?? (_) {},
                      ),
                      StudioListTile.toggle(
                        title: const Text('Reminder'),
                        value: true,
                        onChanged: (_) {},
                      ),
                      StudioListTile(
                        title: const Text('Reminder time'),
                        trailingText: const Text('09:30'),
                        onTap: () {},
                      ),
                    ],
                  ),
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

Rect _chevron(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(StudioListTile).last,
        matching: find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == '_ChevronPainter',
        ),
      )
      .first,
);

void main() {
  for (final input in RawInput.values) {
    testWidgets('one height, one end edge (${input.name})', (tester) async {
      await _show(tester, input: input);
      final rows = find.byType(StudioListTile);
      final heights = [
        for (var i = 0; i < 3; i++) tester.getSize(rows.at(i)).height,
      ];
      expect(heights.toSet(), hasLength(1), reason: '$heights');
      final box = tester.getRect(find.byType(StudioCheckbox));
      final track = tester.getRect(find.byType(StudioSwitch));
      expect(box.right, track.right);
      expect(_chevron(tester).right, track.right);
    });
  }

  testWidgets('right to left, the box and the switch start one edge', (
    tester,
  ) async {
    await _show(tester, input: RawInput.touch, direction: TextDirection.rtl);
    expect(
      tester.getRect(find.byType(StudioCheckbox)).left,
      tester.getRect(find.byType(StudioSwitch)).left,
    );
  });

  testWidgets('a press on the words ticks it; it is heard as one checkbox', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    bool? told;
    await _show(tester, input: RawInput.touch, onDone: (v) => told = v);
    expect(
      tester.getSemantics(find.byType(StudioListTile).first),
      isSemantics(
        label: 'Done',
        hasCheckedState: true,
        isChecked: false,
        hasToggledState: false,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('Done'));
    expect(told, isTrue);
    handle.dispose();
  });
}
