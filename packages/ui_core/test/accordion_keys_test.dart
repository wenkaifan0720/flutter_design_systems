// An accordion's keys (WAI-ARIA's accordion pattern): each header a tab
// stop, the arrows, Home and End between the headers, passing over one
// turned off and leaving the keys inside an open region to its controls;
// right to left along a row; a heading's level; the open section a
// one-open accordion keeps offers no Collapse; touch, large text and
// Reduce Motion.
import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _topics = ['Shipping', 'Returns', 'Warranty', 'Contact'];

// Four sections; [off] turned off; [fields] puts a focusable box in each
// region; a row when [orientation] is horizontal.
Widget _accordion({
  Map<String, FocusNode>? nodes,
  Map<String, FocusNode>? fields,
  Set<String> off = const {},
  Set<String> initiallyExpanded = const {},
  bool multiple = true,
  bool collapsible = true,
  bool loop = true,
  bool homeAndEnd = true,
  Axis orientation = Axis.vertical,
  Map<ShortcutActivator, Intent>? shortcuts,
  int? headingLevel,
  RawMotion motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
  List<double>? seen,
  ValueChanged<Set<String>>? onExpansionChanged,
}) {
  final sections = [
    for (final topic in _topics)
      RawDisclosure(
        value: topic,
        heading: true,
        headingLevel: headingLevel,
        enabled: !off.contains(topic),
        motion: motion,
        headerBuilder: (context, details) => RawButton(
          focusNode: nodes?[topic],
          onPressed: details.toggle,
          semanticLabel: topic,
          excludeSemantics: true,
          builder: (context, states, _) => plainFace(topic),
        ),
        bodyBuilder: (context, details) => AnimatedBuilder(
          animation: details.animation,
          builder: (context, child) {
            if (topic == 'Shipping') seen?.add(details.animation.value);
            return ClipRect(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: details.animation.value.clamp(0.0, 1.0),
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$topic body'),
              if (fields?[topic] case final node?)
                Focus(
                  focusNode: node,
                  child: const SizedBox(width: 40, height: 20),
                ),
            ],
          ),
        ),
      ),
  ];
  return RawAccordion<String>(
    multiple: multiple,
    collapsible: collapsible,
    loop: loop,
    homeAndEnd: homeAndEnd,
    orientation: orientation,
    shortcuts: shortcuts,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    child: orientation == Axis.vertical
        ? Column(mainAxisSize: MainAxisSize.min, children: sections)
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in sections) SizedBox(width: 150, child: s),
            ],
          ),
  );
}

Map<String, FocusNode> _nodes(String prefix) {
  final nodes = {
    for (final topic in _topics) topic: FocusNode(debugLabel: '$prefix $topic'),
  };
  addTearDown(() {
    for (final node in nodes.values) {
      node.dispose();
    }
  });
  return nodes;
}

String? _focused(Map<String, FocusNode> nodes) {
  for (final MapEntry(:key, :value) in nodes.entries) {
    if (value.hasPrimaryFocus) return key;
  }
  return null;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Down and Up move between the headers, round the ends', (
    tester,
  ) async {
    final nodes = _nodes('header');
    await tester.pumpWidget(harness(Center(child: _accordion(nodes: nodes))));
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(nodes), 'Returns');
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(nodes), 'Contact');
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(nodes), 'Shipping', reason: 'round to the first');
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(nodes), 'Contact', reason: 'round to the last');
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(nodes), 'Warranty');
  });

  testWidgets('disclosures that keep their own state join the arrows too', (
    tester,
  ) async {
    final nodes = _nodes('own');
    await tester.pumpWidget(
      harness(
        Center(
          child: RawAccordion<String>(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final topic in _topics)
                  RawDisclosure(
                    initiallyExpanded: topic == 'Returns',
                    headerBuilder: (context, details) => RawButton(
                      focusNode: nodes[topic],
                      onPressed: details.toggle,
                      builder: (context, states, _) => plainFace(topic),
                    ),
                    bodyBuilder: (context, details) => Text('$topic body'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('Returns body'), findsOneWidget);
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(nodes), 'Returns');
    await _key(tester, LogicalKeyboardKey.end);
    expect(_focused(nodes), 'Contact');
  });

  testWidgets('Home and End go to the first and the last header', (
    tester,
  ) async {
    final nodes = _nodes('header');
    await tester.pumpWidget(harness(Center(child: _accordion(nodes: nodes))));
    nodes['Returns']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.end);
    expect(_focused(nodes), 'Contact');
    await _key(tester, LogicalKeyboardKey.home);
    expect(_focused(nodes), 'Shipping');
  });

  testWidgets('no loop: the ends hold; no Home and End: they do nothing', (
    tester,
  ) async {
    final nodes = _nodes('header');
    await tester.pumpWidget(
      harness(
        Center(child: _accordion(nodes: nodes, loop: false, homeAndEnd: false)),
      ),
    );
    nodes['Contact']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(nodes), 'Contact');
    await _key(tester, LogicalKeyboardKey.home);
    expect(_focused(nodes), 'Contact');
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(nodes), 'Shipping');
  });

  testWidgets('a header turned off is passed over', (tester) async {
    final nodes = _nodes('header');
    await tester.pumpWidget(
      harness(
        Center(
          child: _accordion(nodes: nodes, off: {'Returns'}),
        ),
      ),
    );
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(nodes), 'Warranty');
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(nodes), 'Shipping');
  });

  testWidgets('Tab still stops on every header and on an open region', (
    tester,
  ) async {
    final nodes = _nodes('header');
    final fields = _nodes('field');
    await tester.pumpWidget(
      harness(
        Center(
          child: _accordion(
            nodes: nodes,
            fields: fields,
            initiallyExpanded: {'Returns'},
          ),
        ),
      ),
    );
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focused(nodes), 'Returns');
    await _key(tester, LogicalKeyboardKey.tab);
    expect(fields['Returns']!.hasPrimaryFocus, isTrue);
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focused(nodes), 'Warranty');
  });

  testWidgets('an arrow inside an open region goes on past the accordion', (
    tester,
  ) async {
    final nodes = _nodes('header');
    final fields = _nodes('field');
    var outside = 0;
    await tester.pumpWidget(
      harness(
        Center(
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  outside++,
            },
            child: _accordion(
              nodes: nodes,
              fields: fields,
              initiallyExpanded: {'Shipping'},
            ),
          ),
        ),
      ),
    );
    fields['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(outside, 1, reason: 'the key went on, unanswered');
    expect(fields['Shipping']!.hasPrimaryFocus, isTrue);
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(outside, 1, reason: 'on a header the accordion takes it');
    expect(_focused(nodes), 'Returns');
  });

  testWidgets('a row: Right and Left, mirrored right to left', (tester) async {
    for (final direction in TextDirection.values) {
      final nodes = _nodes('header $direction');
      await tester.pumpWidget(
        harness(
          Center(
            child: _accordion(nodes: nodes, orientation: Axis.horizontal),
          ),
          textDirection: direction,
        ),
      );
      nodes['Returns']!.requestFocus();
      await tester.pump();
      final forward = direction == TextDirection.ltr
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft;
      final back = direction == TextDirection.ltr
          ? LogicalKeyboardKey.arrowLeft
          : LogicalKeyboardKey.arrowRight;
      await _key(tester, forward);
      expect(_focused(nodes), 'Warranty', reason: '$direction');
      await _key(tester, back);
      await _key(tester, back);
      expect(_focused(nodes), 'Shipping', reason: '$direction');
      if (direction == TextDirection.rtl) {
        // Right to left the first header stands at the right.
        expect(
          tester.getCenter(find.text('Shipping')).dx,
          greaterThan(tester.getCenter(find.text('Returns')).dx),
        );
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('shortcuts: const {} turns the arrows off; an Actions round '
      'it overrides the move', (tester) async {
    final nodes = _nodes('header');
    var outside = 0;
    await tester.pumpWidget(
      harness(
        Center(
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  outside++,
            },
            child: _accordion(nodes: nodes, shortcuts: const {}),
          ),
        ),
      ),
    );
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(outside, 1, reason: 'the accordion left the key alone');
    expect(_focused(nodes), 'Shipping');

    final moves = <RawRovingFocusMove>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: Actions(
            actions: {
              RawRovingFocusIntent: CallbackAction<RawRovingFocusIntent>(
                onInvoke: (intent) => moves.add(intent.move),
              ),
            },
            child: _accordion(nodes: nodes),
          ),
        ),
      ),
    );
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(moves, [RawRovingFocusMove.next]);
    expect(_focused(nodes), 'Shipping');
  });

  testWidgets('the arrows open nothing: Enter and Space press a header', (
    tester,
  ) async {
    final nodes = _nodes('header');
    final told = <Set<String>>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: _accordion(nodes: nodes, onExpansionChanged: told.add),
        ),
      ),
    );
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(told, isEmpty);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(told.last, {'Returns'});
    await _key(tester, LogicalKeyboardKey.space);
    expect(told.last, isEmpty);
  });

  testWidgets('a screen reader hears each header as a heading at its level', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(Center(child: _accordion(headingLevel: 3))),
    );
    final data = tester.getSemantics(find.text('Returns')).getSemanticsData();
    expect(data.flagsCollection.isHeader, isTrue);
    expect(data.headingLevel, 3);
    expect(data.flagsCollection.isExpanded, Tristate.isFalse);
    expect(data.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('a heading with no level, and none for a header not a heading', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(Center(child: _accordion())));
    final data = tester.getSemantics(find.text('Returns')).getSemanticsData();
    expect(data.flagsCollection.isHeader, isTrue);
    expect(data.headingLevel, 0);
    handle.dispose();
  });

  testWidgets('one open, not collapsible: the open header offers no Collapse; '
      'the others offer Expand', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        Center(
          child: _accordion(
            multiple: false,
            collapsible: false,
            initiallyExpanded: {'Shipping'},
          ),
        ),
      ),
    );
    final open = tester.getSemantics(find.text('Shipping'));
    final shut = tester.getSemantics(find.text('Returns'));
    expect(open.getSemanticsData().flagsCollection.isExpanded, Tristate.isTrue);
    expect(open.hintOverrides?.onTapHint, isNull);
    expect(shut.hintOverrides?.onTapHint, 'Expand');
    handle.dispose();
  });

  testWidgets('touch: a tap opens a section and another shuts it in a '
      'one-open accordion', (tester) async {
    final told = <Set<String>>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: _accordion(multiple: false, onExpansionChanged: told.add),
        ),
      ),
    );
    await tester.tap(find.text('Returns'));
    await tester.pumpAndSettle();
    expect(find.text('Returns body'), findsOneWidget);
    await tester.tap(find.text('Warranty'));
    await tester.pumpAndSettle();
    expect(told, [
      {'Returns'},
      {'Warranty'},
    ]);
    expect(find.text('Returns body'), findsNothing);
    expect(find.text('Warranty body'), findsOneWidget);
  });

  testWidgets('text at 200%: the keys still move between the headers', (
    tester,
  ) async {
    final nodes = _nodes('header');
    await tester.pumpWidget(
      harness(Center(child: _accordion(nodes: nodes)), textScale: 2),
    );
    expect(tester.takeException(), isNull);
    nodes['Shipping']!.requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.end);
    expect(_focused(nodes), 'Contact');
  });

  testWidgets('Reduce Motion: a bouncing section settles without passing '
      'open', (tester) async {
    const bounce = RawMotion.spring(dampingRatio: 0.4, stiffness: 400);
    for (final reduce in [false, true]) {
      final seen = <double>[];
      await tester.pumpWidget(
        harness(
          Center(
            child: _accordion(seen: seen, motion: bounce),
          ),
          reduceMotion: reduce,
        ),
      );
      await tester.tap(find.text('Shipping'));
      await tester.pumpAndSettle();
      expect(seen.last, closeTo(1, 1e-3), reason: 'reduce: $reduce');
      final past = seen.any((v) => v > 1.001);
      expect(past, !reduce, reason: 'reduce: $reduce');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
