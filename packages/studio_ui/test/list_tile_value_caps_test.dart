// A row's value at its end stands on its title's line: both are centred on
// their capitals, so "09:30" does not ride above "Reminder time".
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

// The cap height the RawCapCenter around [text] centres it by.
double _capFactor(WidgetTester tester, Finder text) {
  RenderObject? node = tester.renderObject(text);
  while (node is! RenderCapCenter) {
    node = node!.parent;
  }
  return node.effectiveCapHeightFactor;
}

// Where [text]'s capitals' middle is drawn: its baseline less half the cap
// height, [factor] of its size.
double _capMiddle(WidgetTester tester, Finder text, double factor) {
  final line = tester.renderObject<RenderParagraph>(text);
  final painter = TextPainter(
    text: line.text,
    textDirection: line.textDirection,
    textScaler: line.textScaler,
  )..layout(maxWidth: line.size.width);
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  painter.dispose();
  final size = line.textScaler.scale(line.text.style!.fontSize!);
  return line.localToGlobal(Offset.zero).dy + baseline - factor * size / 2;
}

void main() {
  testWidgets('a value stands on its title\'s capitals, in the row middle', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(390 * 2, 400 * 2);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: studioPages,
        builder: (context, app) =>
            StudioHost(brightness: Brightness.light, child: app!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: StudioListTile(
              title: const Text('Reminder time'),
              trailingText: const Text('09:30'),
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = tester.getCenter(find.byType(StudioListTile)).dy;
    final title = find.text('Reminder time');
    final factor = _capFactor(tester, title);
    expect(_capMiddle(tester, title, factor), closeTo(row, 0.5));
    expect(_capMiddle(tester, find.text('09:30'), factor), closeTo(row, 0.5));
  });
}
