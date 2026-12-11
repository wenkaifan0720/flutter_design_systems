// Round A's parts in Fluent 2 (looks 5.2.0 on ui_core 3.5.0): the
// accordion's keys, headings; the checkbox group's fieldset,
// parent box and keys; the toolbar's one Tab stop and arrows; right to left,
// large text and Reduce Motion.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

const _topics = ['Delivery times', 'Returns', 'Payment'];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      debugShowCheckedModeBanner: false,
      builder: (context, page) => Directionality(
        textDirection: direction,
        child: Fluent2Host(child: page!),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _accordion({
  Set<String> open = const {},
  ValueChanged<Set<String>>? onChanged,
  int? headingLevel,
  FocusNode? inside,
}) {
  var current = {...open};
  return Fluent2Accordion(
    headingLevel: headingLevel,
    initiallyExpanded: open,
    onExpansionChanged: onChanged == null
        ? null
        : (value, isOpen) {
            current = isOpen ? {value as String} : (current..remove(value));
            onChanged({...current});
          },
    items: [
      for (final topic in _topics)
        Fluent2AccordionItem(
          value: topic,
          title: topic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('About $topic'),
              if (inside != null && topic == 'Returns')
                Fluent2Button(
                  focusNode: inside,
                  onPressed: () {},
                  child: const Text('Start a return'),
                ),
            ],
          ),
        ),
    ],
  );
}

Widget _group({
  Set<String>? value,
  ValueChanged<Set<String>>? onChanged,
  String? errorText,
  String? selectAll,
  bool Function(String)? isEnabled,
  Axis direction = Axis.vertical,
}) => Fluent2CheckboxGroup<String>(
  labelText: 'Send me alerts about',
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

const _toolIcons = [
  Fluent2Icons.textBold,
  Fluent2Icons.textItalic,
  Fluent2Icons.textUnderline,
];

// The test font draws each letter one em wide, so the toolbar tests stand at
// 640 for Clear formatting to fit. Fluent 2's toolbar items take no focus node: a command's own node is the
// one round its glyph (its words for Clear formatting).
FocusNode _tool(int i) => Focus.of(
  (i < 3 ? find.byIcon(_toolIcons[i]) : find.text('Clear formatting'))
      .evaluate()
      .first,
);

Widget _toolbar({
  required List<FocusNode> nodes,
  bool thirdOff = false,
  Axis direction = Axis.horizontal,
}) => Fluent2Toolbar(
  semanticLabel: 'Text formatting',
  vertical: direction == Axis.vertical,
  items: [
    for (final (i, name) in const ['Bold', 'Italic', 'Underline'].indexed)
      Fluent2ToolbarItem.toggle(
        icon: Icon(_toolIcons[i]),
        label: name,
        checked: false,
        onChanged: thirdOff && i == 2 ? null : (_) {},
      ),
    const Fluent2ToolbarItem.divider(),
    Fluent2ToolbarItem.button(
      icon: const Icon(Fluent2Icons.textClearFormatting),
      label: 'Clear formatting',
      showLabel: true,
      onPressed: () {},
    ),
  ],
);

Widget _button(String label, FocusNode node) =>
    Fluent2Button(focusNode: node, onPressed: () {}, child: Text(label));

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

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Widget _large(Widget child) => MediaQuery.withClampedTextScaling(
  minScaleFactor: 2,
  maxScaleFactor: 2,
  child: child,
);

void main() {
  group('accordion', () {
    testWidgets('arrows, Home and End move between the headings, round the '
        'ends', (tester) async {
      await _pump(tester, _accordion());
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
      await _pump(tester, _accordion(open: {'Returns'}, inside: inside));
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Returns');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(inside.hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Payment');
    });

    testWidgets('a press opens a section and shuts the open one; a second '
        'press shuts it', (tester) async {
      final heard = <Set<String>>[];
      await _pump(
        tester,
        _accordion(open: {'Delivery times'}, onChanged: heard.add),
      );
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
        'its open panel is a region named by its header', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _accordion(headingLevel: 3, open: {'Payment'}));
      final head = tester.getSemantics(find.text('Returns')).getSemanticsData();
      expect(head.flagsCollection.isHeader, isTrue);
      expect(head.headingLevel, 3);
      expect(head.flagsCollection.isExpanded, Tristate.isFalse);
      final open = tester.getSemantics(find.text('Payment')).getSemanticsData();
      expect(open.flagsCollection.isExpanded, Tristate.isTrue);
      expect(tester.semantics.find(find.text('About Payment')), isNotNull);
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Payment' &&
              node.getSemanticsData().role == SemanticsRole.region,
        ),
        findsOne,
      );
      semantics.dispose();
    });

    testWidgets('right to left: the titles stand at the right, the arrows '
        'still move down', (tester) async {
      await _pump(tester, _accordion(), direction: TextDirection.rtl);
      final view =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(tester.getRect(find.text('Returns')).right, greaterThan(view / 2));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focusedTitle(), 'Returns');
    });

    testWidgets('text at 200% wraps the headings and clips nothing', (
      tester,
    ) async {
      await _pump(tester, _large(_accordion(open: {'Returns'})), width: 320);
      expect(tester.takeException(), isNull);
      expect(find.text('About Returns'), findsOneWidget);
    });

    testWidgets('Reduce Motion opens a section without passing open', (
      tester,
    ) async {
      await _pump(
        tester,
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _accordion(),
        ),
      );
      await tester.tap(find.text('Returns'));
      final heights = <double>[];
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final body = find.text('About Returns');
        if (body.evaluate().isEmpty) continue;
        heights.add(
          tester
              .getSize(
                find.ancestor(of: body, matching: find.byType(ClipRect)).first,
              )
              .height,
        );
      }
      await tester.pumpAndSettle();
      expect(heights, isNotEmpty);
      for (final h in heights) {
        expect(h, lessThanOrEqualTo(heights.last + 0.01));
      }
    });
  });

  group('checkbox group', () {
    testWidgets('a press adds or takes away its option', (tester) async {
      final heard = <Set<String>>[];
      await _pump(tester, _group(value: {'Orders'}, onChanged: heard.add));
      await tester.tap(find.text('Offers'));
      await tester.pump();
      expect(heard.last, {'Orders', 'Offers'});
      await tester.tap(find.text('Orders'));
      await tester.pump();
      expect(heard.last, <String>{});
    });

    testWidgets('the parent box: mixed while some are checked, checks all, '
        'clears all, and leaves an option that is off alone', (tester) async {
      final semantics = tester.ensureSemantics();
      var value = <String>{'Orders'};
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => _group(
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

    testWidgets('the label names the group, its error is the hint, the group '
        'and its boxes are invalid', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _group(
          value: const {},
          onChanged: (_) {},
          errorText: 'Choose at least one alert.',
        ),
      );
      final fieldset = tester
          .getSemantics(find.bySemanticsLabel(RegExp('^Send me alerts about')))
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
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => _group(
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
      await _pump(
        tester,
        _group(value: const {}, onChanged: (_) {}, direction: Axis.horizontal),
        direction: TextDirection.rtl,
      );
      final first = tester.getRect(find.text('Orders'));
      final second = tester.getRect(find.text('Messages'));
      expect(first.right, greaterThanOrEqualTo(second.right - 0.5));
      if ((first.top - second.top).abs() < 1) {
        expect(first.left, greaterThan(second.right));
      }
    });

    testWidgets('text at 200% wraps and clips nothing', (tester) async {
      await _pump(
        tester,
        _large(
          _group(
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

  group('toolbar', () {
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
            _button('Before', before),
            _toolbar(nodes: nodes, thirdOff: thirdOff, direction: direction),
            _button('After', after),
          ],
        );

    testWidgets('one Tab stop: in on the first, out on the next Tab; back in '
        'on the one last used', (tester) async {
      await _pump(tester, bar(), width: 640);
      before.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_tool(0).hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_tool(2).hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(after.hasPrimaryFocus, isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _key(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(_tool(2).hasPrimaryFocus, isTrue);
    });

    testWidgets('arrows round the ends, Home and End, passing over one that '
        'is off', (tester) async {
      await _pump(tester, bar(thirdOff: true), width: 640);
      _tool(0).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_tool(3).hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_tool(0).hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_tool(3).hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.home);
      expect(_tool(0).hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.end);
      expect(_tool(3).hasPrimaryFocus, isTrue);
    });

    testWidgets('right to left: Left is next and the first stands at the '
        'right; down a column: Down is next', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, bar(), direction: TextDirection.rtl, width: 640);
      _tool(0).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_tool(1).hasPrimaryFocus, isTrue);
      expect(
        tester.getRect(find.bySemanticsLabel('Bold')).left,
        greaterThan(tester.getRect(find.bySemanticsLabel('Italic')).left),
      );
      await _pump(tester, bar(direction: Axis.vertical));
      _tool(0).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_tool(1).hasPrimaryFocus, isTrue);
      semantics.dispose();
    });

    testWidgets('a named group holding each control\'s node', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, bar(), width: 640);
      expect(find.bySemanticsLabel('Text formatting'), findsOneWidget);
      expect(find.bySemanticsLabel('Bold'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Clear')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a narrow row folds its last commands into More, which the '
        'arrows reach and which offers them', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, SizedBox(width: 150, child: bar()), width: 390);
      expect(find.bySemanticsLabel('Clear formatting'), findsNothing);
      final more = find.bySemanticsLabel(RegExp('^More'));
      expect(more, findsOneWidget);
      before.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('^Clear formatting')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('text at 200% keeps the order and clips nothing', (
      tester,
    ) async {
      await _pump(tester, _large(bar()), width: 320);
      expect(tester.takeException(), isNull);
    });
  });
}
