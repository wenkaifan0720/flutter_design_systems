// A tree row's plate and its focus bar start at the row's own indent: the parents' guides stand beside the plate,
// whole and in their muted ink, never across it. Chosen, focused and both, at depth 2, left to right and right to
// left, read from the pixels: the guides' columns run unbroken through the row, nothing of the plate or the bar lies
// before the indent, and a chosen plate is ink from its edge to the tree's (no rule and no sliver across it).
import 'dart:ui' as ui;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _long = 'Launch notes';
const _children = <String, List<String>>{
  'Projects': ['Website', 'Mobile app'],
  'Website': ['Brief.pdf', _long],
};
const _rows = [
  'Projects',
  'Website',
  'Brief.pdf',
  _long,
  'Mobile app',
  'Archive',
];

enum _Mark { chosen, focused, chosenFocused }

void main() {
  for (final rtl in const [false, true]) {
    for (final mark in _Mark.values) {
      testWidgets(
        'depth 2, ${mark.name}, ${rtl ? 'RTL' : 'LTR'}: the plate starts past its parents\' guides',
        (tester) async {
          tester.view
            ..physicalSize = const Size(400, 400)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final controller = BrutalTreeController<String>(
            roots: const ['Projects', 'Archive'],
            childrenOf: (node) => _children[node] ?? const [],
            expanded: const ['Projects', 'Website'],
          );
          addTearDown(controller.dispose);
          if (mark != _Mark.focused) controller.select('Brief.pdf');
          final app = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: app,
              child: BrutalApp(
                brightness: Brightness.light,
                builder: (context, child) => Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: child!,
                ),
                home: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: 300,
                      child: BrutalTree<String>(
                        controller: controller,
                        labelOf: (node) => node,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (mark != _Mark.chosen) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pumpAndSettle();
            if (mark == _Mark.focused) {
              for (var i = 0; i < _rows.indexOf('Brief.pdf'); i++) {
                await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
                await tester.pumpAndSettle();
              }
            }
          }
          final tree = tester.getRect(find.byType(BrutalTree<String>));
          final theme = BrutalTheme.of(
            tester.element(find.byType(BrutalTree<String>)),
          );
          final c = theme.colors;
          final rowHeight = theme.controlHeight - 4;
          final top = (tree.top + 2 * rowHeight).round();
          final bottom = (tree.top + 3 * rowHeight).round();
          final boundary =
              app.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final pixels = (await tester.runAsync(() async {
            final image = await boundary.toImage();
            final data = await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            image.dispose();
            return data!.buffer.asUint8List();
          }))!;
          const width = 400;
          Color at(int x, int y) {
            final i = (y * width + x) * 4;
            return Color.fromARGB(
              pixels[i + 3],
              pixels[i],
              pixels[i + 1],
              pixels[i + 2],
            );
          }

          bool near(Color a, Color b) =>
              ((a.r - b.r).abs() * 255) <= 8 &&
              ((a.g - b.g).abs() * 255) <= 8 &&
              ((a.b - b.b).abs() * 255) <= 8;
          // x measured from the tree's start edge, in either direction.
          int col(int fromStart) => rtl
              ? tree.right.round() - 1 - fromStart
              : tree.left.round() + fromStart;
          // The ground: the start of the last row (depth 0, nothing on it).
          final ground = at(col(2), (tree.top + 5.5 * rowHeight).round());
          final guide = Color.alphaBlend(c.textMuted, ground);
          final guides = [for (var d = 0; d < 2; d++) d * 24 + 12];
          for (var y = top; y < bottom; y++) {
            for (final g in guides) {
              expect(
                near(at(col(g), y), guide),
                isTrue,
                reason: 'the guide at $g is whole at y $y: ${at(col(g), y)}',
              );
            }
            for (var x = 0; x < 48; x++) {
              if (guides.any((g) => (x - g).abs() <= 2)) continue;
              expect(
                near(at(col(x), y), ground),
                isTrue,
                reason:
                    'nothing of the row before its indent: x $x, y $y: ${at(col(x), y)}',
              );
            }
          }
          if (mark != _Mark.focused) {
            // Two pixels under the row's top edge: above the words and the focus bar.
            final y = top + 2;
            for (var x = 48; x < tree.width.round(); x++) {
              expect(
                near(at(col(x), y), c.foreground),
                isTrue,
                reason:
                    'the chosen plate is ink across: x $x: ${at(col(x), y)}',
              );
            }
          }
        },
      );
    }
  }
}
