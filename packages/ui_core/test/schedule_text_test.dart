import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A letter of the test's font is as wide as it is high.
const _style = TextStyle(fontSize: 10, height: 1.5);

void main() {
  testWidgets('a high event has its name, and its time under it', (
    tester,
  ) async {
    await _pump(tester, width: 200, height: 60);
    expect(_lines(tester), ['Design review', '9:00 – 10:00']);
  });

  testWidgets('a low one has both in one line', (tester) async {
    await _pump(tester, width: 300, height: 20);
    expect(_lines(tester), ['Design review  9:00 – 10:00']);
  });

  testWidgets('a time without room is shorter, and then left out', (
    tester,
  ) async {
    await _pump(tester, width: 90, height: 70);
    expect(_lines(tester), ['Design review', '9:00']);
    await _pump(tester, width: 30, height: 70, label: 'Tea');
    expect(_lines(tester), ['Tea']);
    await _pump(tester, width: 150, height: 20);
    expect(_lines(tester), ['Design review']);
  });

  testWidgets('a name has up to three lines, but no word is broken', (
    tester,
  ) async {
    await _pump(tester, width: 70, height: 100, label: 'Lunch with our Ana');
    expect(_paragraph(tester).size.height, 3 * 15);
    await _pump(tester, width: 70, height: 100, label: 'Lunch with everybody');
    expect(_paragraph(tester).size.height, 15);
    expect(_paragraph(tester).didExceedMaxLines, isTrue);
  });

  testWidgets('too narrow for a letter it is empty', (tester) async {
    await _pump(tester, width: 8, height: 60);
    expect(_lines(tester), isEmpty);
  });

  testWidgets('a line has the time of an event of some hours, and none for one '
      'of whole days', (tester) async {
    await _pump(
      tester,
      width: 300,
      height: 20,
      form: RawScheduleEventForm.line,
    );
    expect(_lines(tester), ['Design review  9:00']);
    await _pump(
      tester,
      width: 300,
      height: 20,
      form: RawScheduleEventForm.line,
      isBar: true,
    );
    expect(_lines(tester), ['Design review']);
  });

  testWidgets('has room in any box, at any text size', (tester) async {
    for (final scale in [1.0, 2.0, 3.0]) {
      for (final width in [4.0, 20.0, 60.0, 200.0]) {
        for (final height in [6.0, 18.0, 40.0, 200.0]) {
          await _pump(tester, width: width, height: height, scale: scale);
          expect(tester.takeException(), isNull, reason: '$width x $height');
        }
      }
    }
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  required double height,
  String label = 'Design review',
  RawScheduleEventForm form = RawScheduleEventForm.block,
  bool isBar = false,
  double scale = 1,
}) => tester.pumpWidget(
  harness(
    textScale: scale,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        height: height,
        child: RawScheduleEventText(
          RawScheduleEventDetails<Object?>(
            data: null,
            label: label,
            timeLabel: '9:00 – 10:00',
            startLabel: '9:00',
            slot: RawScheduleSlot(
              DateTime(2027, 1, 5, 9),
              DateTime(2027, 1, 5, 10),
            ),
            form: form,
            height: height,
            isBar: isBar,
          ),
          style: _style,
          timeStyle: _style,
        ),
      ),
    ),
  ),
);

List<String> _lines(WidgetTester tester) => [
  for (final text in tester.widgetList<RichText>(find.byType(RichText)))
    text.text.toPlainText(),
];

RenderParagraph _paragraph(WidgetTester tester) =>
    tester.renderObject(find.byType(RichText).first);
