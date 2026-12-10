// A part with an error of its own keeps the size and place it has alone:
// the field round it lays the control out in the room its parent gives,
// whether its slot is the full width, loose or a row's, and puts the message
// under it.
import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_parts.dart';

import 'state_paint.dart';

/// Where [part] paints across a 360 wide [slot]: 'full' gives it the width,
/// 'loose' up to it, 'row' a row's unbounded width. Null when it throws.
Future<({double left, double right})?> _ink(
  WidgetTester tester,
  Widget part,
  String slot,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(900, 900);
  addTearDown(tester.view.reset);
  final area = GlobalKey();
  await tester.pumpWidget(
    stage(
      ClayApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              key: area,
              width: 400,
              height: 480,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 360,
                  child: switch (slot) {
                    'full' => part,
                    'loose' => Align(alignment: Alignment.topLeft, child: part),
                    _ => Row(mainAxisSize: MainAxisSize.min, children: [part]),
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (tester.takeException() != null) return null;
  final p = await paintOf(tester, find.byKey(area), around: 0);
  var left = p.width.toDouble(), right = -1.0;
  for (var y = 0; y < p.height; y++) {
    for (var x = 0; x < p.width; x++) {
      final i = (y * p.width + x) * 4;
      if ((p.rgba[i] - p.rgba[0]).abs() > 4 ||
          (p.rgba[i + 1] - p.rgba[1]).abs() > 4 ||
          (p.rgba[i + 2] - p.rgba[2]).abs() > 4) {
        if (x < left) left = x.toDouble();
        if (x > right) right = x.toDouble();
      }
    }
  }
  return (left: left, right: right);
}

void main() {
  for (final error in [null, 'Wrong']) {
    testWidgets(
      'a time picker in a full slot keeps its size, ${error == null ? 'plain' : 'in error'}',
      (tester) async {
        final ink = await _ink(
          tester,
          ClayTimePicker(
            semanticLabel: 'Reminder',
            value: const ClayTime(hour: 9, minute: 30),
            onChanged: (_) {},
            errorText: error,
          ),
          'full',
        );
        expect(ink, isNotNull, reason: 'it lays out');
        // Its well spans the slot, as it does alone.
        expect(ink!.right, greaterThan(350));
      },
    );
  }
  for (final error in [null, 'Wrong']) {
    testWidgets(
      'a file drop in a full slot keeps its size, ${error == null ? 'plain' : 'in error'}',
      (tester) async {
        final ink = await _ink(
          tester,
          ClayFileDrop(
            labelText: 'Attachment',
            onChoose: () {},
            errorText: error,
          ),
          'full',
        );
        expect(ink, isNotNull, reason: 'it lays out');
        expect(ink!.right, greaterThan(350));
      },
    );
  }
  for (final error in [null, 'Wrong']) {
    testWidgets(
      'a file drop in a loose slot keeps its size, ${error == null ? 'plain' : 'in error'}',
      (tester) async {
        final ink = await _ink(
          tester,
          ClayFileDrop(
            labelText: 'Attachment',
            onChoose: () {},
            errorText: error,
          ),
          'loose',
        );
        expect(ink, isNotNull, reason: 'it lays out');
        expect(ink!.right, greaterThan(350));
      },
    );
  }
}
