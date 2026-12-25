// TermListTile.trailing: words at the end that stand under the title are whole
// there, on as many lines of cells as they need.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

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
  await tester.runAsync(termLoadFonts);
  await tester.pumpWidget(
    TermApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TermListTile(
              title: Text(title),
              trailing: Text(value),
              onTap: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a value under the title is whole (${direction.name})', (
      tester,
    ) async {
      for (final (width, scale) in const [
        (320.0, 1.0),
        (320.0, 1.3),
        (402.0, 1.3),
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
        final title = tester.getRect(find.text('Email'));
        // The row lays its long words out line by line.
        final lines = [
          for (final line in tester.renderObjectList<RenderParagraph>(
            find.byType(RichText),
          ))
            if (line.text.toPlainText().replaceAll(RegExp('[\u200E\u200F]'), '')
                case final words when words.isNotEmpty && _mail.contains(words))
              (
                words,
                MatrixUtils.transformRect(
                  line.getTransformTo(null),
                  Offset.zero & line.size,
                ),
                line.didExceedMaxLines,
                // One run of letters, whichever way the page reads.
                line
                    .getBoxesForSelection(
                      TextSelection(
                        baseOffset: 0,
                        extentOffset: line.text.toPlainText().length,
                      ),
                    )
                    .length,
              ),
        ]..sort((a, b) => a.$2.top.compareTo(b.$2.top));
        expect(lines.map((line) => line.$1).join(), _mail, reason: at);
        for (final (_, line, cut, runs) in lines) {
          expect(cut, isFalse, reason: at);
          expect(runs, 1, reason: at);
          expect(line.top, greaterThanOrEqualTo(title.bottom - 1), reason: at);
          expect(line.left, greaterThanOrEqualTo(16), reason: at);
          expect(line.right, lessThanOrEqualTo(width - 16), reason: at);
        }
        expect(find.bySemanticsLabel(RegExp(_mail)), findsOneWidget);
      }
    });
  }
}
