// Lacquer's select and date field answer a finger as soon as it is down:
// the wash a pointer brings, at its strength under the pointer, over the
// whole well (the audit's "subtle": a quiet move over a large share of the
// part). They showed nothing until the menu or the calendar opened.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');

Future<void> _show(
  WidgetTester tester,
  Widget part,
  Brightness brightness,
) async {
  tester.view
    ..physicalSize = const Size(480, 560)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = brightness == Brightness.dark
      ? LacquerThemeData.dark()
      : LacquerThemeData.light();
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: lacquerPages,
      home: LacquerTheme(
        data: data,
        child: Align(
          alignment: Alignment.topCenter,
          child: RepaintBoundary(
            key: _frame,
            child: ColoredBox(
              color: data.colors.background,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(width: 320, child: part),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final parts = <String, (Widget, String)>{
    'select': (
      LacquerSelect<String>(
        labelText: 'Size',
        value: 's',
        items: const [
          LacquerSelectItem(value: 's', label: Text('Small')),
          LacquerSelectItem(value: 'l', label: Text('Large')),
        ],
        onChanged: (_) {},
      ),
      'Small',
    ),
    'date field': (
      LacquerDatePicker(
        labelText: 'Due',
        value: DateTime(2026, 3, 14),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: (_) {},
      ),
      'Mar 14, 2026',
    ),
  };
  for (final MapEntry(key: name, value: (part, words)) in parts.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('a $name answers a finger while it is down '
          '(${brightness.name})', (tester) async {
        await _show(tester, part, brightness);
        final rest = await paintedPixels(tester, find.byKey(_frame));
        final finger = await tester.startGesture(
          tester.getCenter(find.text(words)),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final held = await paintedPixels(tester, find.byKey(_frame));
        expect(paintedChange(rest, held), showsOnThePart);
        await finger.cancel();
        await tester.pumpAndSettle();
        expect(
          paintedChange(
            rest,
            await paintedPixels(tester, find.byKey(_frame)),
          ).any,
          0,
          reason: 'the wash stayed after the finger left',
        );
      });
    }
  }
}
