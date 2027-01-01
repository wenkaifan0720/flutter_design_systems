// Round A's parts in Carbon (looks 5.2.0 on ui_core 3.5.0): the accordion's
// keys, headings and one-open mode; the checkbox group's fieldset, parent
// box and keys; the toolbar's one Tab stop and arrows; right to left, large
// text and Reduce Motion.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

const _topics = ['Delivery times', 'Returns', 'Payment'];

// The header whose focus node has the focus: the title it holds.
String? _focusedTitle() {
  final at = FocusManager.instance.primaryFocus?.context;
  if (at == null) return null;
  for (final title in _topics) {
    final inside = find.descendant(
      of: find.byElementPredicate((e) => e == at),
      matching: find.text(title),
    );
    if (inside.evaluate().isNotEmpty) return title;
  }
  return null;
}

Widget _accordion({
  bool multiple = true,
  Set<Object?> initiallyExpanded = const {},
  ValueChanged<Set<Object?>>? onExpansionChanged,
  int? headingLevel,
  FocusNode? inside,
}) => CarbonAccordion(
  multiple: multiple,
  initiallyExpanded: initiallyExpanded,
  onExpansionChanged: onExpansionChanged,
  children: [
    for (final topic in _topics)
      CarbonDisclosure(
        value: topic,
        headingLevel: headingLevel,
        title: Text(topic),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('About $topic'),
            if (inside != null && topic == 'Returns')
              CarbonButton(
                focusNode: inside,
                onPressed: () {},
                child: const Text('Start a return'),
              ),
          ],
        ),
      ),
  ],
);

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  group('CarbonAccordion', () {
    testWidgets('arrows, Home and End move between the headings, round the '
        'ends', (tester) async {
      await pumpCarbon(tester, _accordion());
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focusedTitle(), 'Returns');
      await _key(tester, LogicalKeyboardKey.end);
      expect(_focusedTitle(), 'Payment');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focusedTitle(), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_focusedTitle(), 'Payment');
      await _key(tester, LogicalKeyboardKey.home);
      expect(_focusedTitle(), 'Delivery times');
    });

    testWidgets('each heading is a Tab stop, and so is a control in an open '
        'section', (tester) async {
      final inside = FocusNode();
      addTearDown(inside.dispose);
      await pumpCarbon(
        tester,
        _accordion(initiallyExpanded: {'Returns'}, inside: inside),
      );
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Returns');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(inside.hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Payment');
    });

    testWidgets('one open at a time: opening one shuts the other', (
      tester,
    ) async {
      final heard = <Set<Object?>>[];
      await pumpCarbon(
        tester,
        _accordion(
          multiple: false,
          initiallyExpanded: {'Delivery times'},
          onExpansionChanged: heard.add,
        ),
      );
      expect(find.text('About Delivery times'), findsOneWidget);
      await tester.tap(find.text('Returns'));
      await tester.pumpAndSettle();
      expect(find.text('About Delivery times'), findsNothing);
      expect(find.text('About Returns'), findsOneWidget);
      expect(heard.last, {'Returns'});
      await tester.tap(find.text('Returns'));
      await tester.pumpAndSettle();
      expect(find.text('About Returns'), findsNothing);
    });

    testWidgets('a section is a heading at its level, expanded or not, and '
        'its region is named', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpCarbon(
        tester,
        _accordion(headingLevel: 3, initiallyExpanded: {'Payment'}),
      );
      final head = tester.getSemantics(find.text('Returns')).getSemanticsData();
      expect(head.flagsCollection.isHeader, isTrue);
      expect(head.headingLevel, 3);
      expect(head.flagsCollection.isExpanded, Tristate.isFalse);
      final open = tester.getSemantics(find.text('Payment')).getSemanticsData();
      expect(open.flagsCollection.isExpanded, Tristate.isTrue);
      expect(find.bySemanticsLabel('Payment'), findsWidgets);
      semantics.dispose();
    });

    testWidgets('a disclosure alone is no heading and keeps its state', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpCarbon(
        tester,
        const CarbonDisclosure(title: Text('Notes'), child: Text('Kept.')),
      );
      final node = tester.getSemantics(find.text('Notes')).getSemanticsData();
      expect(node.flagsCollection.isHeader, isFalse);
      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      expect(find.text('Kept.'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('right to left: the chevron stands at the left, the arrows '
        'still move down', (tester) async {
      await pumpCarbon(tester, _accordion(), direction: TextDirection.rtl);
      final title = tester.getRect(find.text('Returns'));
      final chevron = tester.getRect(
        find
            .descendant(
              of: find.ancestor(
                of: find.text('Returns'),
                matching: find.byType(Row),
              ),
              matching: find.byType(CarbonIcon),
            )
            .first,
      );
      expect(chevron.center.dx, lessThan(title.left));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focusedTitle(), 'Returns');
    });

    testWidgets('text at 200% wraps the headings and clips nothing', (
      tester,
    ) async {
      await pumpCarbon(
        tester,
        MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: _accordion(initiallyExpanded: {'Returns'}),
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('About Returns'), findsOneWidget);
    });

    testWidgets('Reduce Motion opens a section without passing open', (
      tester,
    ) async {
      await pumpCarbon(
        tester,
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _accordion(),
        ),
      );
      await tester.tap(find.text('Returns'));
      final heights = <double>[];
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final body = find.text('About Returns');
        if (body.evaluate().isNotEmpty) {
          heights.add(tester.getSize(find.byType(ClipRect).at(1)).height);
        }
      }
      expect(heights, isNotEmpty);
      for (final h in heights) {
        expect(h, lessThanOrEqualTo(heights.last + 0.01));
      }
    });
  });

  group('CarbonCheckboxOptions', () {
    Widget group({
      Set<String>? value,
      ValueChanged<Set<String>>? onChanged,
      String? errorText,
      String? selectAll,
      bool Function(String)? isEnabled,
      Axis direction = Axis.vertical,
    }) => CarbonCheckboxOptions<String>(
      legendText: 'Send me alerts about',
      helperText: 'Choose at least one.',
      errorText: errorText,
      options: const ['Orders', 'Messages', 'Offers'],
      labelOf: (v) => v,
      value: value,
      onChanged: onChanged,
      isEnabled: isEnabled,
      selectAllLabel: selectAll,
      direction: direction,
    );

    testWidgets('a press adds or takes away its option; uncontrolled keeps '
        'its own', (tester) async {
      final heard = <Set<String>>[];
      await pumpCarbon(tester, group(value: {'Orders'}, onChanged: heard.add));
      await tester.tap(find.text('Offers'));
      await tester.pump();
      expect(heard.last, {'Orders', 'Offers'});
      await tester.tap(find.text('Orders'));
      await tester.pump();
      expect(heard.last, <String>{});
      await pumpCarbon(
        tester,
        CarbonCheckboxOptions<String>(
          options: const ['A', 'B'],
          labelOf: (v) => v,
          initialValue: const {'A'},
          onChanged: heard.add,
        ),
      );
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(heard.last, {'A', 'B'});
    });

    testWidgets('the parent box: mixed while some are checked, checks all, '
        'clears all, and leaves an option that is off alone', (tester) async {
      final semantics = tester.ensureSemantics();
      var value = <String>{'Orders'};
      await pumpCarbon(
        tester,
        StatefulBuilder(
          builder: (context, setState) => group(
            value: value,
            onChanged: (next) => setState(() => value = next),
            selectAll: 'All alerts',
            isEnabled: (v) => v != 'Offers',
          ),
        ),
      );
      var all = tester.getSemantics(find.text('All alerts')).getSemanticsData();
      expect(all.flagsCollection.isChecked, CheckedState.mixed);
      await tester.tap(find.text('All alerts'));
      await tester.pump();
      expect(value, {'Orders', 'Messages'});
      await tester.tap(find.text('All alerts'));
      await tester.pump();
      expect(value, <String>{});
      all = tester.getSemantics(find.text('All alerts')).getSemanticsData();
      expect(all.flagsCollection.isChecked, CheckedState.isFalse);
      semantics.dispose();
    });

    testWidgets('the legend names the group, its error is the hint, the group '
        'and each box are invalid', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpCarbon(
        tester,
        group(
          value: const {},
          onChanged: (_) {},
          errorText: 'Choose at least one alert.',
        ),
      );
      final fieldset = tester
          .getSemantics(find.bySemanticsLabel('Send me alerts about'))
          .getSemanticsData();
      expect(fieldset.hint, contains('Choose at least one alert.'));
      expect(fieldset.validationResult, SemanticsValidationResult.invalid);
      final box = tester.getSemantics(find.text('Orders')).getSemanticsData();
      expect(box.validationResult, SemanticsValidationResult.invalid);
      expect(box.flagsCollection.isChecked, CheckedState.isFalse);
      semantics.dispose();
    });

    testWidgets('each box is a Tab stop and Space checks it', (tester) async {
      var value = <String>{};
      await pumpCarbon(
        tester,
        StatefulBuilder(
          builder: (context, setState) => group(
            value: value,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      );
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.space);
      expect(value, {'Orders'});
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.space);
      expect(value, {'Orders', 'Messages'});
      await _key(tester, LogicalKeyboardKey.space);
      expect(value, {'Orders'});
    });

    testWidgets('right to left along a row: the first option at the right', (
      tester,
    ) async {
      await pumpCarbon(
        tester,
        group(value: const {}, onChanged: (_) {}, direction: Axis.horizontal),
        direction: TextDirection.rtl,
      );
      expect(
        tester.getRect(find.text('Orders')).left,
        greaterThan(tester.getRect(find.text('Messages')).right),
      );
    });

    testWidgets('text at 200% wraps and clips nothing', (tester) async {
      await pumpCarbon(
        tester,
        MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: group(
            value: const {},
            onChanged: (_) {},
            selectAll: 'All alerts',
            errorText: 'Choose at least one alert.',
          ),
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('CarbonToolbar', () {
    late List<FocusNode> nodes;
    late FocusNode before;
    late FocusNode after;

    setUp(() {
      nodes = List.generate(4, (i) => FocusNode(debugLabel: 'tool $i'));
      before = FocusNode(debugLabel: 'before');
      after = FocusNode(debugLabel: 'after');
    });

    tearDown(() {
      for (final node in [...nodes, before, after]) {
        node.dispose();
      }
    });

    Widget bar({bool thirdOff = false, Axis direction = Axis.horizontal}) =>
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CarbonButton(
              focusNode: before,
              onPressed: () {},
              child: const Text('Before'),
            ),
            CarbonToolbar(
              semanticLabel: 'Text formatting',
              direction: direction,
              children: [
                for (final (i, name) in const [
                  'Bold',
                  'Italic',
                  'Underline',
                  'Clear',
                ].indexed)
                  CarbonIconButton(
                    focusNode: nodes[i],
                    icon: Text(name[0]),
                    semanticLabel: name,
                    selected: i < 3 ? false : null,
                    onPressed: thirdOff && i == 2 ? null : () {},
                  ),
              ],
            ),
            CarbonButton(
              focusNode: after,
              onPressed: () {},
              child: const Text('After'),
            ),
          ],
        );

    testWidgets('one Tab stop: in on the first, out on the next Tab; back in '
        'on the one last used', (tester) async {
      await pumpCarbon(tester, bar());
      before.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);
      expect(nodes[0].hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(nodes[2].hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(after.hasPrimaryFocus, isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _key(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(nodes[2].hasPrimaryFocus, isTrue);
    });

    testWidgets('arrows round the ends, Home and End, passing over one that '
        'is off', (tester) async {
      await pumpCarbon(tester, bar(thirdOff: true));
      nodes[0].requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(nodes[3].hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(nodes[0].hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(nodes[3].hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.home);
      expect(nodes[0].hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.end);
      expect(nodes[3].hasPrimaryFocus, isTrue);
    });

    testWidgets('right to left: Left is next; down a column: Down is next', (
      tester,
    ) async {
      await pumpCarbon(tester, bar(), direction: TextDirection.rtl);
      nodes[0].requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(nodes[1].hasPrimaryFocus, isTrue);
      expect(
        tester.getRect(find.text('B')).left,
        greaterThan(tester.getRect(find.text('I')).left),
      );
      await pumpCarbon(tester, bar(direction: Axis.vertical));
      nodes[0].requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(nodes[1].hasPrimaryFocus, isTrue);
    });

    testWidgets('a named group holding each control\'s node', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpCarbon(tester, bar());
      expect(find.bySemanticsLabel('Text formatting'), findsOneWidget);
      final bold = tester
          .getSemantics(find.bySemanticsLabel('Bold'))
          .getSemanticsData();
      expect(bold.flagsCollection.isButton, isTrue);
      expect(bold.flagsCollection.isSelected, Tristate.isFalse);
      semantics.dispose();
    });

    testWidgets('text at 200% keeps the order and clips nothing', (
      tester,
    ) async {
      await pumpCarbon(
        tester,
        MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: bar(),
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
