// ClayListTile.trailingText: at large text on a phone the value stands under the
// title, from where the title starts, and there it is whole, on as many lines as it needs.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_ui.dart';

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
  await tester.runAsync(clayLoadFonts);
  await tester.pumpWidget(
    ClayApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ClayListTile(
              title: Text(title),
              trailingText: value,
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
    testWidgets(
      'a value under the title starts there, whole (${direction.name})',
      (tester) async {
        for (final (width, scale) in const [
          (320.0, 1.5),
          (320.0, 2.0),
          (402.0, 2.0),
        ]) {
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
          final title = _lines(tester, 'Email').single;
          for (final line in _lines(tester, _mail)) {
            expect(
              line.top,
              greaterThanOrEqualTo(title.bottom - 4),
              reason: at,
            );
            expect(line.left, greaterThanOrEqualTo(16), reason: at);
            expect(line.right, lessThanOrEqualTo(width - 16), reason: at);
            expect(
              ltr ? line.left - title.left : title.right - line.right,
              closeTo(0, 1),
              reason: at,
            );
          }
        }
      },
    );
  }
}
