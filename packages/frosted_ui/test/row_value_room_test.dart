// The value of a settings row, a form row or a fact stands beside its title
// while both have room; a value too wide for that (an e-mail address on a phone, large text)
// stands under the title, whole, and nothing runs off the row.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

const _mail = 'alexandra.montgomery@northwind-traders.com';

final _rows = <String, Widget Function(String title, String value)>{
  'settings row': (title, value) => FrostedSettingsGroup(
    title: const Text('Account'),
    children: [
      FrostedValueRow(title: Text(title), value: Text(value), onPressed: () {}),
    ],
  ),
  'form row': (title, value) =>
      FrostedFormRow(label: Text(title), value: Text(value), onPressed: () {}),
  'fact': (title, value) => FrostedDescriptionList(
    children: [
      FrostedKeyValue(label: Text(title), value: Text(value), onPressed: () {}),
    ],
  ),
};

Future<void> _show(
  WidgetTester tester,
  Widget row, {
  required double width,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.runAsync(frostedLoadFonts);
  await tester.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(padding: const EdgeInsets.all(16), child: row),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The paragraph that draws [words].
RenderParagraph _paragraph(WidgetTester tester, String words) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(words), matching: find.byType(RichText)),
    );

/// How many lines [words] stand on.
int _lines(WidgetTester tester, String words) => {
  for (final box in _paragraph(tester, words).getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: words.length),
  ))
    box.top.round(),
}.length;

void main() {
  for (final MapEntry(key: name, value: row) in _rows.entries) {
    for (final direction in TextDirection.values) {
      testWidgets('$name, ${direction.name}: a long value stands whole under '
          'the title', (tester) async {
        for (final width in const [320.0, 402.0]) {
          for (final scale in const [1.0, 1.3, 2.0]) {
            await _show(
              tester,
              row('Email', _mail),
              width: width,
              scale: scale,
              direction: direction,
            );
            final at = '$width wide, ${scale}x';
            expect(tester.takeException(), isNull, reason: at);
            final title = tester.getRect(find.text('Email'));
            final value = tester.getRect(find.text(_mail));
            expect(value.left, greaterThanOrEqualTo(16), reason: at);
            expect(value.right, lessThanOrEqualTo(width - 16), reason: at);
            expect(value.top, greaterThanOrEqualTo(title.bottom), reason: at);
            expect(_lines(tester, 'Email'), 1, reason: at);
            final words = _paragraph(tester, _mail);
            expect(words.didExceedMaxLines, isFalse, reason: at);
            expect(
              words.size.width,
              greaterThanOrEqualTo(
                words.getMinIntrinsicWidth(double.infinity).clamp(0, 100),
              ),
              reason: at,
            );
            // Both start at the row's reading start.
            direction == TextDirection.ltr
                ? expect(value.left, moreOrLessEquals(title.left), reason: at)
                : expect(
                    value.right,
                    moreOrLessEquals(title.right),
                    reason: at,
                  );
          }
        }
      });

      testWidgets('$name, ${direction.name}: a value with room stands beside '
          'the title', (tester) async {
        for (final width in const [320.0, 402.0, 1024.0]) {
          await _show(
            tester,
            row('Currency', 'USD'),
            width: width,
            direction: direction,
          );
          final title = tester.getRect(find.text('Currency'));
          final value = tester.getRect(find.text('USD'));
          final at = '$width wide';
          expect(_lines(tester, 'USD'), 1, reason: at);
          expect(
            value.center.dy,
            moreOrLessEquals(title.center.dy, epsilon: 1),
            reason: at,
          );
          direction == TextDirection.ltr
              ? expect(value.left, greaterThan(title.right), reason: at)
              : expect(value.right, lessThan(title.left), reason: at);
        }
      });
    }
  }

  testWidgets('a long title wraps beside its value while its longest word has '
      'room', (tester) async {
    await _show(
      tester,
      _rows['settings row']!('Monthly spending limit for the household', '2'),
      width: 320,
    );
    const title = 'Monthly spending limit for the household';
    expect(_lines(tester, title), greaterThan(1));
    expect(
      tester.getRect(find.text('2')).left,
      greaterThan(tester.getRect(find.text(title)).right),
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets(
      'a fact and its note end at the row\'s end beside the label and '
      'start with it under it (${direction.name})',
      (tester) async {
        final ltr = direction == TextDirection.ltr;
        Widget fact(String value) => FrostedDescriptionList(
          children: [
            FrostedKeyValue(
              label: const Text('Date'),
              value: Text(value),
              subtitle: const Text('8:12 AM'),
            ),
          ],
        );
        await _show(tester, fact('Oct 28'), width: 320, direction: direction);
        for (final line in ['Oct 28', '8:12 AM']) {
          final at = tester.getRect(find.text(line));
          expect(ltr ? at.right : at.left, ltr ? 304 : 16, reason: line);
        }
        const long = 'Wednesday, October 28, 2026, in the morning';
        await _show(tester, fact(long), width: 320, direction: direction);
        final label = tester.getRect(find.text('Date'));
        for (final line in [long, '8:12 AM']) {
          final at = tester.getRect(find.text(line));
          expect(at.top, greaterThan(label.bottom), reason: line);
          expect(ltr ? at.left : at.right, ltr ? 16 : 304, reason: line);
        }
      },
    );
  }

  testWidgets("a fact's amount with no room stands under its label, whole", (
    tester,
  ) async {
    const fact = FrostedDescriptionList(
      children: [
        FrostedKeyValue(
          label: Text('Balance'),
          valueWidget: FrostedAmount(1234567.89),
        ),
      ],
    );
    final amount = find.byType(FrostedAmount);
    await _show(tester, fact, width: 402);
    final label = tester.getRect(find.text('Balance'));
    final beside = tester.getRect(amount);
    expect(beside.right, 402 - 16);
    expect(beside.center.dy, moreOrLessEquals(label.center.dy, epsilon: 1));

    await _show(tester, fact, width: 320, scale: 2);
    final under = tester.getRect(amount);
    expect(under.top, greaterThan(tester.getRect(find.text('Balance')).bottom));
    expect(under.left, 16);
    // As wide as it asks to be: no digit is cut off.
    expect(
      under.width,
      tester
          .renderObject<RenderBox>(amount)
          .getMaxIntrinsicWidth(double.infinity),
    );
  });

  testWidgets('a control that fills the width it gets stands under its label', (
    tester,
  ) async {
    await _show(
      tester,
      FrostedFormRow(
        label: const Text('Units'),
        trailing: FrostedSegmentedButton<String>(
          label: 'Units',
          fill: true,
          segments: const [
            FrostedButtonSegment('metric', Text('Metric')),
            FrostedButtonSegment('imperial', Text('Imperial')),
          ],
          value: 'metric',
          onChanged: (_) {},
        ),
      ),
      width: 320,
    );
    final strip = tester.getRect(find.byType(FrostedSegmentedButton<String>));
    expect(strip.left, 16);
    expect(strip.right, 304);
    expect(
      strip.top,
      greaterThanOrEqualTo(tester.getRect(find.text('Units')).bottom),
    );
  });
}
