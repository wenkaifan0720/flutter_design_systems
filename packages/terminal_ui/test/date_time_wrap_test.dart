// A day and a time at 200% text, in the look's own fonts: where both do not
// fit, the time moves under the day, and a day wider than the field breaks
// after a separator.
import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart' show TermFramePainter;
import 'package:terminal_ui/terminal_ui.dart';

import 'new_parts_b3_test.dart' show host;

Future<void> _fonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final bare = family.startsWith('packages/')
        ? family.split('/').skip(2).join('/')
        : family;
    for (final name in {family, bare, 'packages/terminal_ui/$bare'}) {
      final loader = FontLoader(name);
      for (final font
          in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }
}

void main() {
  setUpAll(_fonts);

  testWidgets('200% text: the time moves under the day, no overflow', (
    tester,
  ) async {
    for (final width in const <double>[440.0, 320.0]) {
      await tester.pumpWidget(
        host(
          TermDateTimePicker(
            labelText: 'Call at',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            currentDate: DateTime(2026, 12, 10),
            onChanged: (_) {},
            errorText: 'Choose a weekday',
          ),
          scale: 2,
          width: width,
        ),
      );
      expect(tester.takeException(), isNull, reason: '$width wide');
      // The frame takes the lines: the day starts under the label on the
      // top line, and the time ends above the bottom line.
      final frame = tester.getRect(
        find
            .byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is TermFramePainter,
            )
            .first,
      );
      final label = tester.getRect(find.text('Call at'));
      final month = tester.getRect(find.text('12').first);
      final minute = tester.getRect(find.text('30').first);
      expect(month.top, greaterThanOrEqualTo(label.bottom), reason: '$width');
      expect(
        minute.bottom,
        lessThanOrEqualTo(frame.bottom - label.height),
        reason: '$width',
      );
    }
    final year = tester.getRect(find.text('2026').first);
    final hour = tester.getRect(
      find
          .byWidgetPredicate(
            (w) => w is Text && (w.data == '9' || w.data == '09'),
          )
          .first,
    );
    expect(hour.top, greaterThan(year.top));
  });

  testWidgets('200% text: the month head keeps its year, in whole words', (
    tester,
  ) async {
    // A phone's width: the field and 16 each side.
    tester.view.physicalSize = const Size(352, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        TermDateTimePicker(
          labelText: 'Call at',
          value: DateTime(2026, 12, 14, 9, 30),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          currentDate: DateTime(2026, 12, 10),
          onChanged: (_) {},
        ),
        scale: 2,
        width: 320.0,
      ),
    );
    await tester.tap(find.bySemanticsLabel(RegExp('[Dd]ate|[Cc]alendar')).last);
    await tester.pumpAndSettle();
    final head = tester.renderObject<RenderParagraph>(
      find.text('December 2026'),
    );
    // Nothing of it is cut off the head.
    expect(
      head.getMaxIntrinsicHeight(head.size.width),
      lessThanOrEqualTo(head.size.height + 0.01),
    );
    // A line break comes between the month and the year, not in a word:
    // the month's letters stand on one line.
    final month = head.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 'December'.length),
    );
    expect({for (final box in month) box.top}, hasLength(1));
    // Each day's figures stand whole, clear of the next day's.
    expect(
      tester.getRect(find.text('15').last).left,
      greaterThanOrEqualTo(tester.getRect(find.text('14').last).right),
    );
  });
}
