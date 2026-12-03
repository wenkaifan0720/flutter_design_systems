// The tree's rows, as Carbon's tree view: every depth has one row height;
// each row's wash spans the tree; its words stand 40 in and 16 more a level;
// no guides. Over
// depth 0/1/2 x hover, focus, selected, selected + focus x day/night x
// left to right/right to left x 100%/200% text. With CARBON_PROOF_OUT set it
// writes every row's and words' rect there (tree_rows.json)
// and a picture of each case.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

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

final String? _out = Platform.environment['CARBON_PROOF_OUT'];

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : carbonRegisteredFamily(family),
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
              final tree = CarbonTreeController<String>(
                roots: const ['Fiction', 'Poetry'],
                childrenOf: (n) => _kids[n] ?? const [],
              )..expandAll();
              addTearDown(tree.dispose);
              if (state.startsWith('selected')) tree.select(target);
              await tester.pumpWidget(
                RepaintBoundary(
                  key: const ValueKey('shot'),
                  child: CarbonApp(
                    debugShowCheckedModeBanner: false,
                    brightness: brightness,
                    home: Directionality(
                      textDirection: direction,
                      child: CarbonScreen(
                        scroll: false,
                        body: SizedBox(
                          height: 460,
                          child: CarbonTree<String>(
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
              final box = tester.getRect(find.byType(CarbonTree<String>));
              for (final label in _depth.keys) {
                final words = find.text(label);
                final rowFinder = find
                    .ancestor(of: words, matching: find.byType(CarbonFrame))
                    .first;
                final row = tester.getRect(rowFinder);
                final text = tester.getRect(words);
                rows[label] = {
                  'depth': _depth[label],
                  'row': _r(row),
                  'text': _r(text),
                };
                final depth = _depth[label]!;
                // The row and its wash span the tree at every depth.
                expect(row.left, moreOrLessEquals(box.left));
                expect(row.right, moreOrLessEquals(box.right));
                // The words: 40 in, 16 more a level.
                expect(inward(text, row), moreOrLessEquals(40.0 + 16 * depth));
                // No guides down the levels.
                expect(
                  find.descendant(
                    of: rowFinder,
                    matching: find.byType(CarbonRule),
                  ),
                  findsNothing,
                );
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
                expect(rtl ? ps - cs : cs - ps, moreOrLessEquals(16));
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
