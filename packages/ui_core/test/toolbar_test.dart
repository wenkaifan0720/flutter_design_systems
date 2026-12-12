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
}
