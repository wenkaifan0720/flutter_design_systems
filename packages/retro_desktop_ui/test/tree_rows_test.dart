// Tree rows at every depth (addendum C1): a child row stands as tall as a top row with the same padding inside it, its
// indent moves only where its words start (right of its parent's, by one step), and its lit band is the whole row, as
// a list view's selection was on the period's desks: never a pill that hugs the words. Retro Desktop draws no guide
// line, so nothing can touch one. Measured at depth 0, 1 and 2, at rest, under a pointer, selected, focused from the
// keyboard and both, by day and by night, left to right and right to left, at 100% and 200% text.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart';

const _depth = {'Documents': 0, 'Letters': 1, '2026': 2};

List<String> _children(String node) => switch (node) {
  'Documents' => const ['Letters', 'Taxes'],
  'Letters' => const ['2026', '2025'],
  _ => const [],
};

String _r(Rect r) =>
    '(${r.left.toStringAsFixed(1)}, ${r.top.toStringAsFixed(1)}, ${r.width.toStringAsFixed(1)} x ${r.height.toStringAsFixed(1)})';

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        for (final state in [
          'rest',
          'hover',
          'selected',
          'focus',
          'selected+focus',
        ]) {
          testWidgets(
            'tree rows ${brightness.name} ${direction.name} ${scale}x $state',
            variant: const TargetPlatformVariant({TargetPlatform.macOS}),
            (tester) async {
              tester.view
                ..physicalSize = const Size(900, 700)
                ..devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              final tree = RawTreeController<String>(
                roots: const ['Documents', 'Pictures'],
                childrenOf: _children,
                expanded: const ['Documents', 'Letters'],
              );
              addTearDown(tree.dispose);
              late RetroDesktopThemeData theme;
              await tester.pumpWidget(
                RetroDesktopApp(
                  brightness: brightness,
                  debugShowCheckedModeBanner: false,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(scale)),
                    child: Directionality(
                      textDirection: direction,
                      child: child!,
                    ),
                  ),
                  home: Builder(
                    builder: (context) {
                      theme = RetroDesktopTheme.of(context);
                      return Center(
                        child: SizedBox(
                          width: 420,
                          height: 520,
                          child: RetroDesktopTreeView<String>(
                            controller: tree,
                            labelOf: (name) => name,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
              await tester.pumpAndSettle();
              final mouse = await tester.createGesture(
                kind: PointerDeviceKind.mouse,
              );
              await mouse.addPointer(location: Offset.zero);
              addTearDown(mouse.removePointer);
              Finder row(String name) => find
                  .ancestor(
                    of: find.text(name),
                    matching: find.byType(RetroDesktopHighlight),
                  )
                  .first;
              // The band: the row's ground in the highlight.
              Rect? lit(String name) {
                final band = find.descendant(
                  of: row(name),
                  matching: find.byWidgetPredicate(
                    (w) =>
                        w is DecoratedBox &&
                        w.decoration is ShapeDecoration &&
                        (w.decoration as ShapeDecoration).color ==
                            theme.colors.highlight,
                  ),
                );
                return band.evaluate().isEmpty
                    ? null
                    : tester.getRect(band.first);
              }

              final top = tester.getRect(row('Documents'));
              final topWords = tester.getRect(find.text('Documents'));
              final rtl = direction == TextDirection.rtl;
              String? previous;
              for (final MapEntry(key: name, value: depth) in _depth.entries) {
                if (state.startsWith('selected')) tree.select(name);
                await tester.pumpAndSettle();
                if (state.endsWith('focus')) {
                  // From the keyboard: Tab into the tree, then the arrows to the row.
                  if (FocusManager.instance.primaryFocus?.context
                          ?.findAncestorWidgetOfExactType<
                            RetroDesktopTreeView<String>
                          >() ==
                      null) {
                    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                    await tester.pumpAndSettle();
                  }
                  for (
                    var i = 0;
                    i < 6 &&
                        !tester
                            .widget<RetroDesktopHighlight>(row(name))
                            .focused;
                    i++
                  ) {
                    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
                    await tester.pumpAndSettle();
                  }
                  expect(
                    tester.widget<RetroDesktopHighlight>(row(name)).focused,
                    isTrue,
                    reason: name,
                  );
                }
                if (state == 'hover') {
                  await mouse.moveTo(tester.getCenter(find.text(name)));
                  await tester.pumpAndSettle();
                }
                final r = tester.getRect(row(name)),
                    w = tester.getRect(find.text(name));
                final band = lit(name);
                // One height and one band at every depth.
                expect(
                  r.height,
                  top.height,
                  reason: '$name: a child row as tall as a top row',
                );
                expect(
                  r.width,
                  top.width,
                  reason: '$name: the row spans the tree',
                );
                expect(
                  r.left,
                  top.left,
                  reason: '$name: the indent moves the words, not the row',
                );
                if (state.startsWith('selected')) {
                  expect(
                    band,
                    r,
                    reason: '$name: the lit band is the whole row',
                  );
                } else {
                  expect(band, isNull, reason: '$name: lit only when chosen');
                }
                // The words start right of the parent's (left of it, right to left), by one step.
                if (previous != null) {
                  final p = tester.getRect(find.text(previous));
                  if (rtl) {
                    expect(
                      p.right - w.right,
                      18,
                      reason: '$name inside $previous',
                    );
                  } else {
                    expect(
                      w.left - p.left,
                      18,
                      reason: '$name inside $previous',
                    );
                  }
                }
                // The words keep the same room above and below at every depth.
                expect(w.top - r.top, topWords.top - top.top, reason: name);
                // ignore: avoid_print
                print(
                  'C1 ${brightness.name} ${direction.name} ${scale}x $state depth $depth "$name": '
                  'row ${_r(r)} band ${band == null ? '-' : _r(band)} words ${_r(w)}'
                  '${tester.widget<RetroDesktopHighlight>(row(name)).focused ? ' ring' : ''}',
                );
                previous = name;
              }
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
