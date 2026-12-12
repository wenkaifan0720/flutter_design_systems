import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

void main() {
  setUpAll(loadFaces);
  const boxes = {
    'ASCII': TermBoxSet.ascii,
    'custom glyphs': TermBoxSet(
      glyphs: TermBoxGlyphs(corner: '*', horizontal: '=', vertical: ':'),
    ),
    'light': TermBoxSet.light,
    'heavy': TermBoxSet.heavy,
    'double': TermBoxSet.doubled,
    'rounded': TermBoxSet.rounded,
    'dashed': TermBoxSet.dashed,
  };

  for (final box in boxes.entries) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('$scale× ${box.key} frame encloses a wrapped button', (
        tester,
      ) async {
        final shot = GlobalKey();
        final body = GlobalKey();
        final theme = TermThemeData.light().copyWith(
          box: box.value,
          grid: const TermGrid(fontSize: 16, lineHeight: 22),
        );
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: termPages,
            home: MediaQuery.withClampedTextScaling(
              minScaleFactor: scale,
              maxScaleFactor: scale,
              child: TermTheme(
                data: theme,
                child: Center(
                  child: RepaintBoundary(
                    key: shot,
                    child: SizedBox(
                      width: 350,
                      child: TermPane(
                        title: const Text('Running timer'),
                        trailing: const Text('ST-101'),
                        focused: false,
                        style: const TermStyle(
                          sideColor: WidgetStatePropertyAll(Color(0xffff00ff)),
                        ),
                        child: Builder(
                          builder: (context) {
                            final grid = context.termGrid;
                            // Leave a partial row before the two lines of type.
                            return SizedBox(
                              key: body,
                              height: grid.lineHeight * 3.8,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: SizedBox(
                                  width: grid.cols(11),
                                  child: TermButton(
                                    label: const Text('Switch task'),
                                    onPressed: () {},
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final grid = tester.element(find.byType(TermPane)).termGrid;
        final line = grid.lineHeight;
        final label = tester.getRect(find.textContaining('ST-101'));
        final content = tester.getRect(find.byKey(body));
        final title = tester.getRect(find.textContaining('Running timer'));
        final buttonText = tester.getRect(find.textContaining('Switch task'));
        expect(buttonText.height, greaterThan(line * 1.5));
        expect(buttonText.bottom, lessThanOrEqualTo(content.bottom + 0.5));

        // The trailing words stay on the title row or occupy the last row: the
        // pane's last whole line, under the content and what is left of its
        // own last line.
        final moved = scale == 2;
        final pane = tester.getRect(find.byType(TermPane));
        expect(label.top, closeTo(moved ? pane.bottom - line : title.top, 0.5));
        if (moved) {
          expect(label.top, inInclusiveRange(content.bottom, pane.bottom));
        }

        // Find the actual border ink in the columns before a bottom label.
        final origin = tester.getTopLeft(find.byKey(shot));
        final edgeRows = (await tester.runAsync(() async {
          final boundary =
              shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final rows = <double>[];
          for (
            var y = ((content.bottom - origin.dy - line) * 2).floor();
            y < image.height;
            y++
          ) {
            for (var x = (grid.cols(2) * 2).ceil(); x < grid.cols(6) * 2; x++) {
              final i = (y * image.width + x) * 4;
              if (bytes.getUint8(i) > 210 &&
                  bytes.getUint8(i + 1) < 60 &&
                  bytes.getUint8(i + 2) > 210 &&
                  bytes.getUint8(i + 3) > 100) {
                rows.add(origin.dy + y / 2);
                break;
              }
            }
          }
          image.dispose();
          return rows;
        }))!;
        expect(edgeRows, isNotEmpty);
        expect(edgeRows.first, greaterThanOrEqualTo(content.bottom));
        final centre = (edgeRows.first + edgeRows.last) / 2;
        expect(centre, closeTo(content.bottom + line / 2, line / 4));
        if (moved) expect(centre, closeTo(label.center.dy, line / 4));
      });
    }
  }
}
