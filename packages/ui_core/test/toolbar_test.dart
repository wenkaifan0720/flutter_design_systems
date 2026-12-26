// A toolbar (WAI-ARIA's toolbar pattern): one tab stop, entered on the
// control last focused; the arrows, Home and End between its controls,
// mirrored right to left and down a column; controls turned off passed
// over; a text field keeps its own arrows and a segmented button hands
// them on at its ends; a named group to a screen reader. Its overflow
// layout folds the last controls into the overflow control as the room
// or the text size asks, out of sight, focus and the semantics tree.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _labels = ['Bold', 'Italic', 'Underline', 'Link'];

Map<String, FocusNode> _nodes(List<String> names) {
  final nodes = {for (final n in names) n: FocusNode(debugLabel: n)};
  addTearDown(() {
    for (final node in nodes.values) {
      node.dispose();
    }
  });
  return nodes;
}

Widget _button(
  String label, {
  FocusNode? node,
  bool enabled = true,
  List<String>? pressed,
  double width = 60,
}) => RawButton(
  focusNode: node,
  onPressed: enabled ? () => pressed?.add(label) : null,
  semanticLabel: label,
  excludeSemantics: true,
  builder: (context, states, _) =>
      SizedBox(width: width, height: 32, child: plainFace(label)),
);

// [before] and [after] stand outside the toolbar.
Widget _page({
  required Map<String, FocusNode> nodes,
  Set<String> off = const {},
  Axis orientation = Axis.horizontal,
  bool loop = true,
  bool homeAndEnd = true,
  List<String>? pressed,
  Widget? extra,
  String? semanticLabel = 'Formatting',
}) {
  final controls = [
    for (final label in _labels)
      _button(
        label,
        node: nodes[label],
        enabled: !off.contains(label),
        pressed: pressed,
      ),
    ?extra,
  ];
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _button('Before', node: nodes['Before']),
      RawToolbar(
        orientation: orientation,
        loop: loop,
        homeAndEnd: homeAndEnd,
        semanticLabel: semanticLabel,
        child: Flex(
          direction: orientation,
          mainAxisSize: MainAxisSize.min,
          children: controls,
        ),
      ),
      _button('After', node: nodes['After']),
    ],
  );
}

String? _focused(Map<String, FocusNode> nodes) {
  for (final MapEntry(:key, :value) in nodes.entries) {
    if (value.hasPrimaryFocus) return key;
  }
  return null;
}

Future<void> _key(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool shift = false,
}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('one tab stop: Tab enters on the first control and the next '
      'Tab leaves', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(harness(Center(child: _page(nodes: nodes))));
    nodes['Before']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focused(nodes), 'Bold');
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focused(nodes), 'After');
    await _key(tester, LogicalKeyboardKey.tab, shift: true);
    expect(_focused(nodes), 'Bold');
    await _key(tester, LogicalKeyboardKey.tab, shift: true);
    expect(_focused(nodes), 'Before');
  });

  testWidgets('Tab comes back to the control last focused, by key or by a '
      'press', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(harness(Center(child: _page(nodes: nodes))));
    nodes['Bold']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), 'Underline');
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focused(nodes), 'After');
    await _key(tester, LogicalKeyboardKey.tab, shift: true);
    expect(_focused(nodes), 'Underline');
    // A press on Link, then away and back.
    nodes['Link']!.requestFocus();
    await tester.pump();
    nodes['Before']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focused(nodes), 'Link');
  });

  testWidgets('Right and Left round the ends; Home and End', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(harness(Center(child: _page(nodes: nodes))));
    nodes['Bold']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), 'Italic');
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focused(nodes), 'Link', reason: 'round to the last');
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), 'Bold', reason: 'round to the first');
    await _key(tester, LogicalKeyboardKey.end);
    expect(_focused(nodes), 'Link');
    await _key(tester, LogicalKeyboardKey.home);
    expect(_focused(nodes), 'Bold');
  });

  testWidgets('no loop: the ends hold', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(
      harness(Center(child: _page(nodes: nodes, loop: false))),
    );
    nodes['Link']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), 'Link');
  });

  testWidgets('a control turned off is passed over', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(
      harness(
        Center(
          child: _page(nodes: nodes, off: {'Italic'}),
        ),
      ),
    );
    nodes['Bold']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), 'Underline');
  });

  testWidgets('right to left: Left is the next control', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(
      harness(
        Center(child: _page(nodes: nodes)),
        textDirection: TextDirection.rtl,
      ),
    );
    expect(
      tester.getCenter(find.text('Bold')).dx,
      greaterThan(tester.getCenter(find.text('Italic')).dx),
    );
    nodes['Bold']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focused(nodes), 'Italic');
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), 'Bold');
  });

  testWidgets('a column: Down and Up', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(
      harness(
        Center(
          child: _page(nodes: nodes, orientation: Axis.vertical),
        ),
      ),
    );
    nodes['Bold']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(nodes), 'Italic');
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(nodes), 'Bold');
  });

  testWidgets('in a toolbar that scrolls, the control a key lands on comes '
      'into view', (tester) async {
    for (final direction in TextDirection.values) {
      final nodes = _nodes(_labels);
      await tester.pumpWidget(
        harness(
          Center(
            child: SizedBox(
              width: 150,
              child: RawToolbar(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final label in _labels)
                        _button(label, node: nodes[label], width: 80),
                    ],
                  ),
                ),
              ),
            ),
          ),
          textDirection: direction,
        ),
      );
      nodes['Bold']!.requestFocus();
      await tester.pump();
      final room = tester.getRect(find.byType(SingleChildScrollView));
      for (final (key, label) in [
        (LogicalKeyboardKey.end, 'Link'),
        (LogicalKeyboardKey.home, 'Bold'),
        (LogicalKeyboardKey.end, 'Link'),
      ]) {
        await _key(tester, key);
        expect(_focused(nodes), label);
        final box = nodes[label]!.rect;
        expect(
          box.left >= room.left - .5 && box.right <= room.right + .5,
          isTrue,
          reason: '$label at $box in $room, ${direction.name}',
        );
      }
    }
  });

  testWidgets('a text field keeps Left and Right for its caret', (
    tester,
  ) async {
    final nodes = _nodes(['Before', ..._labels, 'After', 'Field']);
    final controller = TextEditingController(text: 'abc');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        Center(
          child: _page(
            nodes: nodes,
            extra: SizedBox(
              width: 80,
              child: EditableText(
                controller: controller,
                focusNode: nodes['Field']!,
                style: const TextStyle(fontSize: 14),
                cursorColor: const Color(0xFF000000),
                backgroundCursorColor: const Color(0xFF808080),
              ),
            ),
          ),
        ),
      ),
    );
    nodes['Field']!.requestFocus();
    await tester.pump();
    controller.selection = const TextSelection.collapsed(offset: 3);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focused(nodes), 'Field');
    expect(controller.selection.baseOffset, 2);
  });

  testWidgets('a segmented button in it moves inside itself and hands an '
      'arrow past its ends on', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(
      harness(
        Center(
          child: _page(
            nodes: nodes,
            extra: RawSegmentedButton<String>(
              options: const ['Left', 'Centre', 'Right'],
              selected: const {'Left'},
              onSelectionChanged: (_) {},
              itemBuilder: (context, value, states) =>
                  SizedBox(width: 50, height: 32, child: plainFace(value)),
            ),
          ),
        ),
      ),
    );
    nodes['Link']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowRight);
    final segment = FocusManager.instance.primaryFocus!;
    expect(_focused(nodes), isNull, reason: 'into the segments');
    expect(
      tester.getCenter(find.text('Left')).dx,
      closeTo(tester.getCenter(find.byWidget(segment.context!.widget)).dx, 60),
    );
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), isNull, reason: 'still in the segments');
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focused(nodes), 'Bold', reason: 'past the last, round the toolbar');
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focused(nodes), isNull, reason: 'back into the segments');
    await _key(tester, LogicalKeyboardKey.home);
    expect(_focused(nodes), 'Bold', reason: "Home is the toolbar's");
  });

  testWidgets('a screen reader hears a named group of controls', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final nodes = _nodes(['Before', ..._labels, 'After']);
    await tester.pumpWidget(harness(Center(child: _page(nodes: nodes))));
    final group = tester.getSemantics(find.byType(RawToolbar));
    expect(group.label, 'Formatting');
    final names = <String>[];
    group.visitChildren((node) {
      names.add(node.label);
      return true;
    });
    expect(names, _labels);
    handle.dispose();
  });

  testWidgets('touch: a tap presses a control', (tester) async {
    final nodes = _nodes(['Before', ..._labels, 'After']);
    final pressed = <String>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: _page(nodes: nodes, pressed: pressed),
        ),
      ),
    );
    await tester.tap(find.text('Underline'));
    expect(pressed, ['Underline']);
  });

  group('RawToolbarOverflow', () {
    Widget overflow({
      double width = 400,
      List<List<int>>? seen,
      List<String>? pressed,
      Map<String, FocusNode>? nodes,
      bool Function(int)? isSeparator,
      List<String> labels = const ['Cut', 'Copy', '|', 'Paste', 'Find'],
    }) => SizedBox(
      width: width,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawToolbar(
          semanticLabel: 'Editing',
          child: RawToolbarOverflow(
            spacing: 4,
            isSeparator: isSeparator,
            overflowBuilder: (context, hidden) {
              seen?.add(hidden);
              return _button('More', node: nodes?['More'], width: 40);
            },
            children: [
              for (final label in labels)
                label == '|'
                    ? const SizedBox(width: 9, height: 32)
                    : _button(label, node: nodes?[label], pressed: pressed),
            ],
          ),
        ),
      ),
    );

    for (final direction in Axis.values) {
      testWidgets('a control is told the room of a ${direction.name} line', (
        tester,
      ) async {
        final told = <BoxConstraints>[];
        await tester.pumpWidget(
          harness(
            Center(
              child: SizedBox(
                width: 400,
                height: 300,
                child: RawToolbar(
                  semanticLabel: 'Editing',
                  orientation: direction,
                  child: RawToolbarOverflow(
                    direction: direction,
                    overflowBuilder: (context, hidden) => const SizedBox(),
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          told.add(constraints);
                          return const SizedBox(width: 60, height: 32);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        // At most the line, so a button of the design system's own cap knows
        // the room there is; never at least it.
        expect(told.last, const BoxConstraints(maxWidth: 400, maxHeight: 300));
      });
    }

    testWidgets('all fit: no overflow control', (tester) async {
      final seen = <List<int>>[];
      await tester.pumpWidget(harness(Center(child: overflow(seen: seen))));
      await tester.pump();
      expect(find.text('Find'), findsOneWidget);
      expect(
        tester.getRect(find.text('Find')).right,
        lessThanOrEqualTo(tester.getRect(find.byType(RawToolbar)).right),
      );
      expect(seen.last, isEmpty);
      final handle = tester.ensureSemantics();
      await tester.pump();
      expect(find.bySemanticsLabel('More'), findsNothing);
      handle.dispose();
    });

    testWidgets('narrow: the last fold into the overflow control, gone from '
        'sight, a tap, the keys and a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      final seen = <List<int>>[];
      final pressed = <String>[];
      final nodes = _nodes(['Cut', 'Copy', 'Paste', 'Find', 'More']);
      // Cut 60 + 4 + Copy 60 + 4 + | 9 + 4 + Paste 60 ... : 180 holds
      // Cut, Copy and More (60 + 4 + 60 + 4 + 40 = 168).
      await tester.pumpWidget(
        harness(
          Center(
            child: overflow(
              width: 180,
              seen: seen,
              pressed: pressed,
              nodes: nodes,
              isSeparator: (i) => i == 2,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [3, 4], reason: 'the separator at its head dropped');
      expect(find.bySemanticsLabel('Paste'), findsNothing);
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      await tester.tap(find.text('Paste'), warnIfMissed: false);
      expect(pressed, isNot(contains('Paste')));
      nodes['Copy']!.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(nodes['More']!.hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(nodes['Cut']!.hasPrimaryFocus, isTrue, reason: 'Paste is out');
      expect(
        tester.getRect(find.text('More')).left,
        greaterThan(tester.getRect(find.text('Copy')).right),
      );
      handle.dispose();
    });

    testWidgets('a separator never ends the line', (tester) async {
      final seen = <List<int>>[];
      // Room for Cut, Copy, the separator and More, not Paste.
      await tester.pumpWidget(
        harness(
          Center(
            child: overflow(width: 190, seen: seen, isSeparator: (i) => i == 2),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [3, 4]);
    });

    testWidgets('right to left: the overflow control stands at the left', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Center(child: overflow(width: 180)),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('More')).right,
        lessThan(tester.getRect(find.text('Copy')).left),
      );
      expect(
        tester.getCenter(find.text('Cut')).dx,
        greaterThan(tester.getCenter(find.text('Copy')).dx),
      );
    });

    testWidgets('they come back as the room does', (tester) async {
      final seen = <List<int>>[];
      await tester.pumpWidget(
        harness(Center(child: overflow(width: 180, seen: seen))),
      );
      await tester.pumpAndSettle();
      expect(seen.last, isNotEmpty);
      await tester.pumpWidget(
        harness(Center(child: overflow(width: 600, seen: seen))),
      );
      await tester.pumpAndSettle();
      expect(seen.last, isEmpty);
      expect(tester.getRect(find.text('Find')).width, greaterThan(0));
    });

    testWidgets('text at 200%: wider labels fold sooner', (tester) async {
      final seen = <List<int>>[];
      Widget wide() => SizedBox(
        width: 400,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: RawToolbar(
            child: RawToolbarOverflow(
              overflowBuilder: (context, hidden) {
                seen.add(hidden);
                return _button('More', width: 40);
              },
              children: [
                for (final label in const ['Cut', 'Copy', 'Paste', 'Find'])
                  RawButton(
                    onPressed: () {},
                    builder: (context, states, _) => Text(label),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(harness(Center(child: wide())));
      await tester.pumpAndSettle();
      expect(seen.last, isEmpty);
      await tester.pumpWidget(harness(Center(child: wide()), textScale: 4));
      await tester.pumpAndSettle();
      expect(seen.last, isNotEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('RawToolbarOverflow by rank', () {
    // As a bar's eight buttons on iOS: Filter, Info and Tag low, Share and
    // Add high, the rest in between.
    const eight = [
      ('Filter', 0),
      ('Share', 2),
      ('Favourite', 1),
      ('Edit', 1),
      ('Info', 0),
      ('Add', 2),
      ('Bookmark', 1),
      ('Tag', 0),
    ];

    Widget ranked({
      double width = 400,
      List<(String, int)> items = eight,
      List<List<int>>? seen,
      Map<String, FocusNode>? nodes,
      bool byRank = true,
    }) => SizedBox(
      width: width,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawToolbar(
          semanticLabel: 'Walk',
          child: RawToolbarOverflow(
            spacing: 4,
            isSeparator: (i) => items[i].$1 == '|',
            priorityOf: byRank ? (i) => items[i].$2 : null,
            overflowBuilder: (context, hidden) {
              seen?.add(hidden);
              return _button('More', node: nodes?['More'], width: 40);
            },
            children: [
              for (final (label, _) in items)
                label == '|'
                    ? const SizedBox(width: 9, height: 32)
                    : _button(label, node: nodes?[label]),
            ],
          ),
        ),
      ),
    );

    // From the start of the line.
    double left(WidgetTester tester, String label) =>
        tester
            .getRect(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(RawButton),
              ),
            )
            .left -
        tester.getRect(find.byType(RawToolbar)).left;

    testWidgets('the lowest folds first wherever it stands, the later of '
        'two alike; what stays keeps its order', (tester) async {
      final seen = <List<int>>[];
      // Five of 60, four apart, and More of 40: 360.
      await tester.pumpWidget(
        harness(Center(child: ranked(width: 362, seen: seen))),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [0, 4, 7]);
      final kept = ['Share', 'Favourite', 'Edit', 'Add', 'Bookmark', 'More'];
      for (var i = 1; i < kept.length; i++) {
        expect(left(tester, kept[i]), greaterThan(left(tester, kept[i - 1])));
      }
      expect(left(tester, 'Share'), 0, reason: 'Filter is out of the line');
      // Room for four: Bookmark, the later of the middle ones, goes next.
      await tester.pumpWidget(
        harness(Center(child: ranked(width: 300, seen: seen))),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [0, 4, 6, 7]);
      // And at the least, More alone.
      await tester.pumpWidget(
        harness(Center(child: ranked(width: 60, seen: seen))),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all of one rank fold from the end, as without ranks', (
      tester,
    ) async {
      final byRank = <List<int>>[], byPlace = <List<int>>[];
      final same = [for (final (label, _) in eight) (label, 1)];
      await tester.pumpWidget(
        harness(
          Center(
            child: Column(
              children: [
                ranked(width: 362, items: same, seen: byRank),
                ranked(width: 362, items: same, seen: byPlace, byRank: false),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(byRank.last, [5, 6, 7]);
      expect(byPlace.last, byRank.last);
    });

    testWidgets('the keys and a screen reader go through what shows, in '
        'reading order', (tester) async {
      final handle = tester.ensureSemantics();
      final nodes = _nodes([for (final (label, _) in eight) label, 'More']);
      await tester.pumpWidget(
        harness(Center(child: ranked(width: 362, nodes: nodes))),
      );
      await tester.pumpAndSettle();
      for (final label in ['Filter', 'Info', 'Tag']) {
        expect(find.bySemanticsLabel(label), findsNothing);
      }
      expect(find.bySemanticsLabel('Share'), findsOneWidget);
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      nodes['Share']!.requestFocus();
      await tester.pump();
      for (final next in ['Favourite', 'Edit', 'Add', 'Bookmark', 'More']) {
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(nodes[next]!.hasPrimaryFocus, isTrue, reason: next);
      }
      handle.dispose();
    });

    for (final byRank in [true, false]) {
      testWidgets('a control that folds with the focus hands it to the '
          'overflow control (${byRank ? 'by rank' : 'by place'})', (
        tester,
      ) async {
        final nodes = _nodes([for (final (label, _) in eight) label, 'More']);
        final leaving = byRank ? 'Filter' : 'Tag';
        await tester.pumpWidget(
          harness(
            Center(
              child: ranked(width: 600, nodes: nodes, byRank: byRank),
            ),
          ),
        );
        await tester.pumpAndSettle();
        nodes[leaving]!.requestFocus();
        await tester.pump();
        await tester.pumpWidget(
          harness(
            Center(
              child: ranked(width: 362, nodes: nodes, byRank: byRank),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(nodes['More']!.hasPrimaryFocus, isTrue);
        // One that stays keeps it.
        nodes['Share']!.requestFocus();
        await tester.pump();
        await tester.pumpWidget(
          harness(
            Center(
              child: ranked(width: 300, nodes: nodes, byRank: byRank),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(nodes['Share']!.hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('a separator stands while a control stands on both sides', (
      tester,
    ) async {
      final seen = <List<int>>[];
      // Copy folds first: Cut | Paste stay, with the separator.
      const four = [('Cut', 1), ('|', 0), ('Copy', 0), ('Paste', 1)];
      await tester.pumpWidget(
        harness(
          Center(
            child: ranked(width: 190, items: four, seen: seen),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [2]);
      // 60 + 4 + 9 + 4: Paste after the separator.
      expect(left(tester, 'Paste') - left(tester, 'Cut'), 77);
      // Cut folds first: the separator at the head of the line goes too,
      // and isn't offered.
      const three = [('Cut', 0), ('|', 1), ('Copy', 1), ('Paste', 1)];
      await tester.pumpWidget(
        harness(
          Center(
            child: ranked(width: 190, items: three, seen: seen),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [0]);
      expect(left(tester, 'Copy'), 0);
    });

    testWidgets('a separator between two folded controls goes with them', (
      tester,
    ) async {
      final seen = <List<int>>[];
      const items = [('Cut', 0), ('|', 0), ('Copy', 0), ('Paste', 2)];
      await tester.pumpWidget(
        harness(
          Center(
            child: ranked(width: 120, items: items, seen: seen),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(seen.last, [0, 1, 2]);
    });

    testWidgets('an overflow control of no size takes no room nor spacing', (
      tester,
    ) async {
      final seen = <List<int>>[];
      await tester.pumpWidget(
        harness(
          Center(
            child: SizedBox(
              width: 300,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: RawToolbar(
                  child: RawToolbarOverflow(
                    spacing: 4,
                    priorityOf: (i) => eight[i].$2,
                    overflowBuilder: (context, hidden) {
                      seen.add(hidden);
                      return const SizedBox.shrink();
                    },
                    children: [for (final (label, _) in eight) _button(label)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Four of 60, four apart, are 252; a fifth makes 316.
      expect(seen.last, [0, 4, 6, 7]);
      expect(tester.getSize(find.byType(RawToolbarOverflow)).width, 252);
    });

    for (final byRank in [true, false]) {
      for (final column in [false, true]) {
        testWidgets('a control too wide for the line folds too where asked, '
            '${byRank ? 'by rank' : 'from the end'}, in a '
            '${column ? 'column' : 'row'}', (tester) async {
          final seen = <List<int>>[];
          Future<Size> line(double room, {required bool squeezesLast}) async {
            await tester.pumpWidget(
              harness(
                Center(
                  child: ConstrainedBox(
                    constraints: column
                        ? BoxConstraints(maxHeight: room)
                        : BoxConstraints(maxWidth: room),
                    child: RawToolbarOverflow(
                      direction: column ? Axis.vertical : Axis.horizontal,
                      spacing: 4,
                      priorityOf: byRank ? (i) => i : null,
                      squeezesLast: squeezesLast,
                      overflowBuilder: (context, hidden) {
                        seen.add(hidden);
                        return const SizedBox.shrink();
                      },
                      children: [
                        for (final long in [60.0, 80.0])
                          column
                              ? SizedBox(width: 32, height: long)
                              : SizedBox(width: long, height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            return tester.getSize(find.byType(RawToolbarOverflow));
          }

          Size sized(double along) =>
              column ? Size(32, along) : Size(along, 32);
          // The one that stays longest: the 80 by rank, else the 60.
          final last = byRank ? 80.0 : 60.0, gone = byRank ? 0 : 1;
          expect(await line(144, squeezesLast: false), sized(144));
          expect(seen.last, isEmpty);
          // As long as the line, and not cut.
          expect(await line(last, squeezesLast: false), sized(last));
          expect(seen.last, [gone]);
          // A point less: squeezed as before, or gone too.
          expect(await line(last - 1, squeezesLast: true), sized(last - 1));
          expect(seen.last, [gone]);
          expect(await line(last - 1, squeezesLast: false), Size.zero);
          expect(seen.last, [0, 1]);
          expect(await line(144, squeezesLast: false), sized(144));
          expect(seen.last, isEmpty);
        });
      }
    }

    testWidgets('right to left: the overflow control at the left, what '
        'stays in its order from the right', (tester) async {
      await tester.pumpWidget(
        harness(
          Center(child: ranked(width: 362)),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(left(tester, 'More'), lessThan(left(tester, 'Bookmark')));
      expect(left(tester, 'Share'), greaterThan(left(tester, 'Favourite')));
      expect(find.text('Filter').hitTestable(), findsNothing);
    });
  });
}
