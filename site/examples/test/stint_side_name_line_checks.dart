// A sidebar's name reads on one line with the title of the page beside it:
// its middle on the title's middle, or, set on a book's line, its baseline
// on the title's. Stood at the sidebar's own top padding, it read as a
// line above the page's head. Looks that set the name across the window's
// top (a masthead, a menu bar, a status line) and looks whose sidebar shows
// no name have no such pair; at 1024 most sidebars fold to a rail without
// one.
import 'dart:math' as math;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

// The name stands across the window's top, over the panes, not beside them, or
// beside the app's own header (Ant Design).
const across = {
  'ant',
  'carbon',
  'civic',
  'fluent2',
  'gloss',
  'retro_desktop',
  'spectrum',
  'studio',
  'terminal',
};

typedef _Line = ({String text, Rect rect, double base, double size});

List<_Line> _lines(WidgetTester tester) => [
  for (final e in find.byType(RichText).evaluate())
    if (e.renderObject case final RenderParagraph p
        when p.attached && p.hasSize)
      (
        text: p.text.toPlainText(includeSemanticsLabels: false).trim(),
        rect: MatrixUtils.transformRect(
          p.getTransformTo(null),
          Offset.zero & p.size,
        ),
        base:
            MatrixUtils.transformPoint(p.getTransformTo(null), Offset.zero).dy +
            p.computeDistanceToActualBaseline(TextBaseline.alphabetic),
        size: p.size.height,
      ),
];

void main() {
  for (final look in looks.where((l) => !across.contains(l))) {
    for (final size in const [Size(1440, 960), Size(1024, 768)]) {
      testWidgets("$look: the sidebar's name on the page title's line at "
          '${size.width.round()}', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = await tester.runAsync(
          () => studies.openStudy(
            look,
            const StintLaunch(place: Place.tasks, detail: true),
          ),
        );
        await tester.pumpWidget(app!);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        final lines = _lines(tester);
        final names = lines.where(
          (l) => l.text.toLowerCase() == 'stint' && l.rect.top < 120,
        );
        if (names.isEmpty) return; // A rail, or a sidebar with no name.
        final name = names.first;
        final rtl =
            Directionality.of(tester.element(find.byType(RichText).first)) ==
            TextDirection.rtl;
        final titles =
            lines
                .where(
                  (l) =>
                      RegExp(
                        r'^task(s|\s+details)\b',
                        caseSensitive: false,
                      ).hasMatch(l.text) &&
                      l.rect.top < 200 &&
                      (rtl
                          ? l.rect.right < name.rect.left
                          : l.rect.left > name.rect.right + 40),
                )
                .toList()
              ..sort((a, b) => b.size.compareTo(a.size));
        expect(titles, isNotEmpty, reason: 'no page title beside the name');
        final title = titles.first;
        final middle = (name.rect.center.dy - title.rect.center.dy).abs();
        final base = (name.base - title.base).abs();
        expect(
          math.min(middle, base),
          lessThanOrEqualTo(1),
          reason:
              '"${name.text}" middle ${name.rect.center.dy.toStringAsFixed(1)} '
              'base ${name.base.toStringAsFixed(1)}; "${title.text}" middle '
              '${title.rect.center.dy.toStringAsFixed(1)} base '
              '${title.base.toStringAsFixed(1)}',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
