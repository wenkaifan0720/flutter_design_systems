// The tree's rows (addendum 2, C1): every depth has one row height and one
// wash inset; the indent moves only where the row starts; the wash clears
// each ancestor's guide; a child's words start right of its parent's. Over
// depth 0/1/2 x hover, focus, selected, selected + focus x day/night x
// left to right/right to left x 100%/200% text. With SKETCH_PROOF_OUT set it
// writes every row's, wash's, words' and guides' rect there (tree_rows.json)
// and a picture of each case.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

const _kids = <String, List<String>>{
  'Fiction': ['Novels', 'Stories'],
  'Novels': ['Orlando', 'Middlemarch'],
};

const _depth = <String, int>{
  'Fiction': 0,
  'Novels': 1,
  'Orlando': 2,
  'Middlemarch': 2,
  'Stories': 1,
  'Poetry': 0,
};

final String? _out = Platform.environment['SKETCH_PROOF_OUT'];

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : sketchRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

List<double> _r(Rect r) => [
  for (final v in [r.left, r.top, r.width, r.height])
    double.parse(v.toStringAsFixed(2)),
];

void main() {
  final cases = <Map<String, Object?>>[];
  setUpAll(() async {
    if (_out != null) await _loadFonts();
  });
  tearDownAll(() {
    final out = _out;
    if (out == null) return;
    Directory(out).createSync(recursive: true);
    File('$out/tree_rows.json')
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(cases));
  });

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        for (final state in ['hover', 'focus', 'selected', 'selected+focus']) {
          for (final target in ['Fiction', 'Novels', 'Orlando']) {
            testWidgets('tree rows: ${brightness.name} ${direction.name} '
                '${scale}x, $state on depth ${_depth[target]}', (tester) async {
              tester.view
                ..physicalSize = const Size(390, 520)
                ..devicePixelRatio = 1;
              tester.platformDispatcher.textScaleFactorTestValue = scale;
              addTearDown(() {
                tester.view.reset();
                tester.platformDispatcher.clearTextScaleFactorTestValue();
                FocusManager.instance.highlightStrategy =
                    FocusHighlightStrategy.automatic;
              });
              final tree = SketchTreeController<String>(
                roots: const ['Fiction', 'Poetry'],
                childrenOf: (n) => _kids[n] ?? const [],
              )..expandAll();
              addTearDown(tree.dispose);
              if (state.startsWith('selected')) tree.select(target);
              await tester.pumpWidget(
                RepaintBoundary(
                  key: const ValueKey('shot'),
                  child: SketchApp(
                    debugShowCheckedModeBanner: false,
                    brightness: brightness,
                    home: Directionality(
                      textDirection: direction,
                      child: SketchScreen(
                        scroll: false,
                        body: SizedBox(
                          height: 460,
                          child: SketchTree<String>(
                            controller: tree,
                            labelOf: (n) => n,
                            semanticLabel: 'Shelves',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              if (state == 'hover') {
                final mouse = await tester.createGesture(
                  kind: PointerDeviceKind.mouse,
                );
                addTearDown(mouse.removePointer);
                await mouse.addPointer(
                  location: tester.getCenter(find.text(target)),
                );
                await tester.pumpAndSettle();
              }
              if (state.endsWith('focus')) {
                FocusManager.instance.highlightStrategy =
                    FocusHighlightStrategy.alwaysTraditional;
                final focus = tester.widget<Focus>(
                  find
                      .ancestor(
                        of: find.text(target),
                        matching: find.byWidgetPredicate(
                          (w) =>
                              w is Focus &&
                              w.focusNode?.debugLabel == 'RawTree row',
                        ),
                      )
                      .first,
                );
                focus.focusNode!.requestFocus();
                await tester.pumpAndSettle();
              }
              expect(tester.takeException(), isNull);
              final rtl = direction == TextDirection.rtl;
              double inward(Rect r, Rect from) =>
                  rtl ? from.right - r.right : r.left - from.left;
              final rows = <String, Map<String, Object?>>{};
              for (final label in _depth.keys) {
                final words = find.text(label);
                final row = tester.getRect(
                  find
                      .ancestor(
                        of: words,
                        matching: find.byType(IntrinsicHeight),
                      )
                      .first,
                );
                final wash = tester.getRect(
                  find.ancestor(
                    of: words,
                    matching: find.byType(SketchHandHighlight),
                  ),
                );
                final text = tester.getRect(words);
                final guides = [
                  for (final g in tester.widgetList<SketchRule>(
                    find.descendant(
                      of: find
                          .ancestor(
                            of: words,
                            matching: find.byType(IntrinsicHeight),
                          )
                          .first,
                      matching: find.byType(SketchRule),
                    ),
                  ))
                    g,
                ];
                final guideRects = [
                  for (final e
                      in find
                          .descendant(
                            of: find
                                .ancestor(
                                  of: words,
                                  matching: find.byType(IntrinsicHeight),
                                )
                                .first,
                            matching: find.byType(SketchRule),
                          )
                          .evaluate())
                    tester.getRect(find.byElementPredicate((x) => x == e)),
                ];
                expect(guides, hasLength(_depth[label]));
                rows[label] = {
                  'depth': _depth[label],
                  'row': _r(row),
                  'wash': _r(wash),
                  'text': _r(text),
                  // A guide's line stands half a pixel in from its box's
                  // start edge.
                  'guides': [
                    for (final g in guideRects)
                      double.parse(
                        (rtl ? g.right - 0.5 : g.left + 0.5).toStringAsFixed(2),
                      ),
                  ],
                  'washClearsGuide': guideRects.isEmpty
                      ? null
                      : double.parse(
                          ((rtl
                                  ? (guideRects.last.right - 0.5) - wash.right
                                  : wash.left - (guideRects.last.left + 0.5)))
                              .toStringAsFixed(2),
                        ),
                };
                final depth = _depth[label]!;
                // The indent moves only where the row starts.
                expect(inward(wash, row), moreOrLessEquals(22.0 * depth));
                // One wash inset at every depth: the chevron's column.
                expect(
                  rtl ? wash.right - text.right : text.left - wash.left,
                  moreOrLessEquals(32),
                );
                // The wash stands clear of every guide (at least 6 px).
                if (guideRects.isNotEmpty) {
                  expect(
                    rows[label]!['washClearsGuide']! as double,
                    greaterThanOrEqualTo(6),
                  );
                }
                // The row holds its words, whatever the text's size.
                expect(row.height, greaterThanOrEqualTo(text.height));
                expect(row.top, lessThanOrEqualTo(text.top));
                expect(row.bottom, greaterThanOrEqualTo(text.bottom));
              }
              // One row height at every depth.
              final heights = {
                for (final r in rows.values) (r['row']! as List<double>)[3],
              };
              expect(heights, hasLength(1));
              // A child's words start right (or, right to left, left) of
              // its parent's, by one indent.
              for (final (child, parent) in [
                ('Novels', 'Fiction'),
                ('Orlando', 'Novels'),
                ('Stories', 'Fiction'),
              ]) {
                final c = rows[child]!['text']! as List<double>;
                final p = rows[parent]!['text']! as List<double>;
                final cs = rtl ? c[0] + c[2] : c[0];
                final ps = rtl ? p[0] + p[2] : p[0];
                expect(rtl ? ps - cs : cs - ps, moreOrLessEquals(22));
              }
              final id =
                  '${brightness.name}_${direction.name}_${scale.toInt()}x_'
                  '${state.replaceAll('+', '_')}_d${_depth[target]}';
              cases.add({
                'case': id,
                'state': state,
                'target': target,
                'rows': rows,
              });
              final out = _out;
              if (out != null && target == 'Novels') {
                final boundary = tester.renderObject<RenderRepaintBoundary>(
                  find.byKey(const ValueKey('shot')),
                );
                await tester.runAsync(() async {
                  final image = await boundary.toImage(pixelRatio: 2);
                  final png = await image.toByteData(
                    format: ui.ImageByteFormat.png,
                  );
                  Directory('$out/tree').createSync(recursive: true);
                  File('$out/tree/$id.png')
                      .writeAsBytesSync(png!.buffer.asUint8List());
                  image.dispose();
                });
              }
            });
          }
        }
      }
    }
  }
}
