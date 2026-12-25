// LedgerSettingRow.value: a value stands at the row's end while the title keeps room
// for its longest word, else under the title, whole: a long e-mail address on a
// phone, or a shorter one at a large text size.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

const _mail = 'alexandra.montgomery@northwind-traders.com';

Future<void> _show(
  WidgetTester tester,
  String title,
  String value, {
  required double width,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.runAsync(ledgerLoadFonts);
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LedgerSettingRow(
              title: Text(title),
              value: Text(value),
              onTap: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

/// Where the lines of [words] stand on the screen.
List<Rect> _lines(WidgetTester tester, String words) {
  final text = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(words), matching: find.byType(RichText)),
  );
  expect(text.didExceedMaxLines, isFalse, reason: words);
  final lines = <int, Rect>{};
  for (final box in text.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: words.length),
  )) {
    final rect = MatrixUtils.transformRect(
      text.getTransformTo(null),
      box.toRect(),
    );
    lines.update(
      box.top.round(),
      (line) => line.expandToInclude(rect),
      ifAbsent: () => rect,
    );
  }
  return [...lines.values];
}

void main() {
  for (final direction in TextDirection.values) {
    final ltr = direction == TextDirection.ltr;

    testWidgets('a value with no room stands under the title, whole '
        '(${direction.name})', (tester) async {
      for (final width in const [320.0, 402.0]) {
        for (final scale in const [1.0, 1.3, 2.0]) {
          final at = '$width wide, text at $scale';
          await _show(
            tester,
            'Email',
            _mail,
            width: width,
            scale: scale,
            direction: direction,
          );
          expect(tester.takeException(), isNull, reason: at);
          final title = _lines(tester, 'Email');
          expect(title, hasLength(1), reason: at);
          for (final line in _lines(tester, _mail)) {
            expect(
              line.top,
              greaterThanOrEqualTo(title.single.bottom - 4),
              reason: at,
            );
            expect(line.left, greaterThanOrEqualTo(16), reason: at);
            expect(line.right, lessThanOrEqualTo(width - 16), reason: at);
            expect(
              ltr
                  ? line.left - title.single.left
                  : title.single.right - line.right,
              closeTo(0, 1),
              reason: at,
            );
          }
        }
      }
    });

    testWidgets('a value with room stands at the row\'s end '
        '(${direction.name})', (tester) async {
      for (final (width, value) in const [(402.0, 'USD'), (1024.0, _mail)]) {
        await _show(tester, 'Email', value, width: width, direction: direction);
        final title = _lines(tester, 'Email').single;
        final end = _lines(tester, value).single;
        expect(end.center.dy, closeTo(title.center.dy, 3), reason: value);
        expect(
          ltr ? end.left > title.right : end.right < title.left,
          isTrue,
          reason: value,
        );
        expect(
          ltr ? end.center.dx > width / 2 : end.center.dx < width / 2,
          isTrue,
          reason: value,
        );
      }
    });
  }

  testWidgets('a value grows with the text size', (tester) async {
    await _show(tester, 'Email', _mail, width: 402);
    final usual = _lines(tester, _mail).first.height;
    await _show(tester, 'Email', _mail, width: 402, scale: 2);
    expect(_lines(tester, _mail).first.height, closeTo(usual * 2, 1));
  });
}
