// The chosen segment takes a click as the others do, as Material's
// SegmentedButton and Radio do (material/segmented_button.dart and
// material/radio.dart in Flutter 3.47: a chosen segment or radio keeps the
// enabled cursor); a turned-off control shows the arrow.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  MouseCursor? cursor() =>
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

  Widget control({required bool enabled}) => GlossApp(
    home: Center(
      child: GlossSegmentedButton<String>(
        segments: const [
          GlossSegment(value: 'week', label: Text('Week')),
          GlossSegment(value: 'month', label: Text('Month')),
        ],
        selected: 'week',
        onChanged: enabled ? (_) {} : null,
      ),
    ),
  );

  testWidgets('the chosen segment and the other one take a click', (
    tester,
  ) async {
    await tester.pumpWidget(control(enabled: true));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Week')));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.click);
    await mouse.moveTo(tester.getCenter(find.text('Month')));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.click);
  });

  testWidgets('a turned-off control shows the arrow', (tester) async {
    await tester.pumpWidget(control(enabled: false));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Week')));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.basic);
  });
}
