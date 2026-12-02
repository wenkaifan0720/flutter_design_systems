// Addendum 2, C1: a tree row has the same height and the same highlight at
// every depth, the indent moving only where its content starts. Every
// state (none, hover, keyboard focus, selected, selected and focused), day
// and night, left to right and right to left, at 100% and 200% text; each
// row's rect and its highlight's are printed as a census line.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/palettes.dart';

const _labels = ['Projects', 'Design', 'Icons.svg'];

const _children = <String, List<String>>{
  'Projects': ['Design'],
  'Design': ['Icons.svg'],
};

// On MinimalApp, on its own ground, as an app runs it.
Widget _tree(Brightness brightness, TextDirection direction, double scale) =>
    MinimalApp(
      light: minimalPaletteTheme('standard', Brightness.light),
      dark: minimalPaletteTheme('standard', Brightness.dark),
      brightness: brightness,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(textDirection: direction, child: app!),
      ),
      home: Center(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MinimalTreeView<String>(
                  roots: const ['Projects'],
                  childrenOf: (node) => _children[node] ?? const <String>[],
                  labelOf: (node) => node,
                  iconBuilder: (context, node, open) => Icon(
                    _children.containsKey(node)
                        ? LucideIcons.folder
                        : LucideIcons.file,
                  ),
                  initiallyExpanded: const ['Projects', 'Design'],
                ),
                MinimalButton(onPressed: () {}, child: const Text('After')),
              ],
            ),
          ),
        ),
      ),
    );

Finder _row(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(Container)).first;

String _r(Rect r) =>
    '(${r.left.toStringAsFixed(1)},${r.top.toStringAsFixed(1)} '
    '${r.width.toStringAsFixed(1)}x${r.height.toStringAsFixed(1)})';

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        final name = '${brightness.name} ${direction.name} ${scale}x';
        testWidgets('rows match at every depth, $name', (tester) async {
          tester.view.physicalSize = const Size(800, 600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final rtl = direction == TextDirection.rtl;
          Decoration? plain(int depth) => tester
              .widget<Container>(_row(_labels[depth]))
              .foregroundDecoration;
          FontWeight? weight(int depth) =>
              tester.widget<Text>(find.text(_labels[depth])).style?.fontWeight;
          for (var depth = 0; depth < 3; depth++) {
            for (final state in [
              'none',
              'hover',
              'focus',
              'selected',
              'selected+focus',
            ]) {
              await tester.pumpWidget(const SizedBox());
              await tester.pumpWidget(_tree(brightness, direction, scale));
              await tester.pumpAndSettle();
              final before = plain(depth);
              final beforeWeight = weight(depth);
              TestGesture? mouse;
              if (state == 'hover') {
                mouse = await tester.createGesture(
                  kind: PointerDeviceKind.mouse,
                );
                await mouse.addPointer(location: Offset.zero);
                await mouse.moveTo(tester.getCenter(_row(_labels[depth])));
              } else if (state != 'none') {
                await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                await tester.pump();
                for (var i = 0; i < depth; i++) {
                  await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
                  await tester.pump();
                }
                if (state.startsWith('selected')) {
                  await tester.sendKeyEvent(LogicalKeyboardKey.space);
                  await tester.pump();
                }
                if (state == 'selected') {
                  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                  await tester.pump();
                }
              }
              await tester.pumpAndSettle();
              final rows = [for (final l in _labels) tester.getRect(_row(l))];
              final texts = [
                for (final l in _labels) tester.getRect(find.text(l)),
              ];
              // Minimal's rows wash on a press and ring for the keyboard; the
              // selected row is said in type (its words at medium weight),
              // and a hover draws nothing, as on every Minimal row.
              final ringed = plain(depth) != before;
              final typed = weight(depth) != beforeWeight;
              for (var d = 0; d < 3; d++) {
                final start = rtl
                    ? rows[d].right - texts[d].right
                    : texts[d].left - rows[d].left;
                // ignore: avoid_print
                print(
                  'C1 $name $state@d$depth  d$d row=${_r(rows[d])} '
                  'highlight=${_r(rows[d])} '
                  'pad.top=${(texts[d].top - rows[d].top).toStringAsFixed(1)} '
                  'pad.bottom=${(rows[d].bottom - texts[d].bottom).toStringAsFixed(1)} '
                  'text.start=${start.toStringAsFixed(1)}'
                  '${d == depth ? ' ring=$ringed type=$typed' : ''}',
                );
              }
              expect(
                ringed,
                state.endsWith('focus'),
                reason: '$state ring on depth $depth',
              );
              expect(
                typed,
                state.startsWith('selected'),
                reason: '$state type on depth $depth',
              );
              for (var d = 1; d < 3; d++) {
                expect(rows[d].height, rows[0].height, reason: 'height d$d');
                expect(rows[d].left, rows[0].left, reason: 'start d$d');
                expect(rows[d].right, rows[0].right, reason: 'end d$d');
                expect(
                  texts[d].top - rows[d].top,
                  texts[0].top - rows[0].top,
                  reason: 'inner top d$d',
                );
                final step = rtl
                    ? texts[d - 1].right - texts[d].right
                    : texts[d].left - texts[d - 1].left;
                expect(step, greaterThan(8), reason: 'child text after parent');
              }
              await mouse?.removePointer();
            }
          }
        });
      }
    }
  }
}
