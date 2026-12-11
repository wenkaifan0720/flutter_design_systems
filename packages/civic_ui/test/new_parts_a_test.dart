// Round A's parts in Civic (looks 5.2.0 on ui_core 3.5.0): the
// accordion's keys, headings; the checkbox group's fieldset,
// parent box and keys; the toolbar's one Tab stop and arrows; right to left,
// large text and Reduce Motion.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    CivicApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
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
}) => CivicAccordion(
  headingLevel: headingLevel,
  initiallyExpanded: {for (final t in open) _topics.indexOf(t)},
  onExpandedChanged: onChanged == null
      ? null
      : (next) => onChanged({for (final i in next) _topics[i]}),
  sections: [
    for (final topic in _topics)
      CivicAccordionSection(
        title: topic,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('About $topic'),
            if (inside != null && topic == 'Returns')
              CivicButton(
                focusNode: inside,
                onPressed: () {},
                child: const Text('Start a return'),
              ),
          ],
        ),
      ),
  ],
);

Widget _group({
  Set<String>? value,
  ValueChanged<Set<String>>? onChanged,
  String? errorText,
  String? selectAll,
  bool Function(String)? isEnabled,
  Axis direction = Axis.vertical,
}) => CivicCheckboxGroup<String>(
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

Widget _toolbar({
  required List<FocusNode> nodes,
  bool thirdOff = false,
  Axis direction = Axis.horizontal,
}) => CivicToolbar(
  semanticLabel: 'Text formatting',
  direction: direction,
  children: [
    for (final (i, (name, glyph)) in const [
      ('Bold', LucideIcons.bold),
      ('Italic', LucideIcons.italic),
      ('Underline', LucideIcons.underline),
    ].indexed)
      CivicIconButton(
        focusNode: nodes[i],
        icon: Icon(glyph),
        semanticLabel: name,
        isSelected: false,
        onPressed: thirdOff && i == 2 ? null : () {},
      ),
    CivicButton.secondary(
      focusNode: nodes[3],
      onPressed: () {},
      child: const Text('Clear formatting'),
    ),
  ],
);

Widget _button(String label, FocusNode node) =>
    CivicButton(focusNode: node, onPressed: () {}, child: Text(label));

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
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Returns');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(inside.hasPrimaryFocus, isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focusedTitle(), 'Payment');
    });

    testWidgets('a press opens and shuts a section; several stay open', (
      tester,
    ) async {
      final heard = <Set<String>>[];
      await _pump(
        tester,
        _accordion(open: {'Delivery times'}, onChanged: heard.add),
      );
      await tester.tap(find.text('Returns'));
      await tester.pumpAndSettle();
      expect(find.text('About Delivery times'), findsOneWidget);
      expect(find.text('About Returns'), findsOneWidget);
      expect(heard.last, {'Delivery times', 'Returns'});
      await tester.tap(find.text('Returns'));
      await tester.pumpAndSettle();
      expect(find.text('About Returns'), findsNothing);
    });

    testWidgets('a section is a heading at its level, expanded or not', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _accordion(headingLevel: 3, open: {'Payment'}));
      final head = tester.getSemantics(find.text('Returns')).getSemanticsData();
      expect(head.flagsCollection.isHeader, isTrue);
      expect(head.headingLevel, 3);
      expect(head.flagsCollection.isExpanded, Tristate.isFalse);
      final open = tester.getSemantics(find.text('Payment')).getSemanticsData();
      expect(open.flagsCollection.isExpanded, Tristate.isTrue);
      expect(tester.semantics.find(find.text('About Payment')), isNotNull);
      semantics.dispose();
    });

    testWidgets('right to left: the titles stand at the right, the arrows '
        'still move down', (tester) async {
      await _pump(tester, _accordion(), direction: TextDirection.rtl);
      final view =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(tester.getRect(find.text('Returns')).right, greaterThan(view / 2));
      await _key(tester, LogicalKeyboardKey.tab);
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

    testWidgets('the legend names the group, its error is the hint, the group '
        'is invalid, its boxes are not', (tester) async {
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
      expect(box.validationResult, SemanticsValidationResult.none);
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
      await _pump(tester, bar());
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
      await _pump(tester, bar(thirdOff: true));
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

    testWidgets('right to left: Left is next and the first stands at the '
        'right; down a column: Down is next', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, bar(), direction: TextDirection.rtl);
      nodes[0].requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(nodes[1].hasPrimaryFocus, isTrue);
      expect(
        tester.getRect(find.bySemanticsLabel('Bold')).left,
        greaterThan(tester.getRect(find.bySemanticsLabel('Italic')).left),
      );
      await _pump(tester, bar(direction: Axis.vertical));
      nodes[0].requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(nodes[1].hasPrimaryFocus, isTrue);
      semantics.dispose();
    });

    testWidgets('a named group holding each control\'s node', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, bar());
      expect(find.bySemanticsLabel('Text formatting'), findsOneWidget);
      expect(find.bySemanticsLabel('Bold'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Clear')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('text at 200% keeps the order and clips nothing', (
      tester,
    ) async {
      await _pump(tester, _large(bar()), width: 320);
      expect(tester.takeException(), isNull);
    });
  });

  group("the hairlines beside a card's lit row", () {
    // A lit row's fill spans the card while a hairline starts at the words:
    // the hairlines a lit row meets stand aside, so its edges are even.
    List<Color> hairlines(WidgetTester tester) => [
      for (final box
          in find
              .descendant(
                of: find.byType(CivicCheckboxGroup<String>),
                matching: find.byType(ColoredBox),
              )
              .evaluate())
        if (box.size?.height == 1) (box.widget as ColoredBox).color,
    ];

    testWidgets('stand aside while a pointer is on the row', (tester) async {
      await _pump(
        tester,
        _group(
          value: const {'Orders'},
          selectAll: 'All alerts',
          onChanged: (_) {},
        ),
      );
      final rest = hairlines(tester);
      expect(rest, hasLength(3));
      expect(rest.every((c) => c.a > 0), isTrue);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('Messages')));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      final lit = hairlines(tester);
      expect(lit[0].a, greaterThan(0));
      expect(lit[1].a, 0);
      expect(lit[2].a, 0);
      await mouse.moveTo(const Offset(1, 800));
      await tester.pumpAndSettle();
      expect(hairlines(tester).every((c) => c.a > 0), isTrue);
    });
  });
}
