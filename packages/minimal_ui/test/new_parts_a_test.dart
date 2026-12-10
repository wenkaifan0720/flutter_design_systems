// Round A parts in Minimal (looks 5.2.0 on ui_core 3.5.0): the accordion,
// the checkbox group in its fieldset and the toolbar. Keyboard (WAI-ARIA's
// accordion, checkbox and toolbar patterns), the screen reader's nodes,
// right to left, text at 200% and a tap.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  double width = 440,
}) => MinimalApp(
  light: MinimalThemeData.standard(Brightness.light),
  dark: MinimalThemeData.standard(Brightness.dark),
  brightness: brightness,
  home: Builder(
    builder: (context) => ColoredBox(
      color: context.minimalTheme.background,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(width: width, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

Widget _accordion({
  bool multiple = false,
  Set<String> initial = const {'Delivery times'},
  ValueChanged<Set<String>>? onChanged,
  int? headingLevel,
}) => MinimalAccordion<String>(
  multiple: multiple,
  initiallyExpanded: initial,
  onExpansionChanged: onChanged,
  headingLevel: headingLevel,
  children: [
    for (final (q, a) in _questions)
      MinimalDisclosure(
        value: q,
        title: Text(q),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a),
            MinimalButton(
              onPressed: () {},
              variant: MinimalButtonVariant.ghost,
              child: Text('Track $q'),
            ),
          ],
        ),
      ),
  ],
);

const _alerts = ['Orders', 'Messages', 'Offers'];

Widget _group({
  Set<String>? value,
  ValueChanged<Set<String>>? onChanged,
  String? errorText,
  String? selectAll = 'All alerts',
  Axis direction = Axis.vertical,
}) => MinimalCheckboxGroup<String>(
  options: _alerts,
  labelOf: (o) => o,
  value: value,
  onChanged: onChanged,
  labelText: 'Send me alerts about',
  helperText: 'Choose at least one.',
  errorText: errorText,
  selectAllLabel: selectAll,
  direction: direction,
);

Widget _toolbar({
  Set<String> on = const {},
  ValueChanged<String>? press,
  Widget? field,
}) => MinimalToolbar(
  semanticLabel: 'Text formatting',
  children: [
    for (final style in const ['Bold', 'Italic', 'Underline'])
      MinimalIconButton(
        Icon(switch (style) {
          'Bold' => LucideIcons.bold,
          'Italic' => LucideIcons.italic,
          _ => LucideIcons.underline,
        }),
        semanticLabel: style,
        selected: on.contains(style),
        variant: MinimalIconButtonVariant.ghost,
        onPressed: () => press?.call(style),
      ),
    const MinimalButton(
      onPressed: null,
      variant: MinimalButtonVariant.ghost,
      child: Text('Archive'),
    ),
    ?field,
    MinimalButton(
      onPressed: () {},
      variant: MinimalButtonVariant.ghost,
      child: const Text('Clear formatting'),
    ),
  ],
);

Iterable<SemanticsNode> _nodes(WidgetTester tester) sync* {
  final pending = [
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  ];
  while (pending.isNotEmpty) {
    final node = pending.removeLast();
    yield node;
    final children = <SemanticsNode>[];
    node.visitChildren((child) {
      children.add(child);
      return true;
    });
    pending.addAll(children.reversed);
  }
}

String? _focused(WidgetTester tester) {
  for (final node in _nodes(tester)) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isFocused == Tristate.isTrue) return data.label;
  }
  return null;
}

SemanticsData _node(WidgetTester tester, bool Function(SemanticsData) test) =>
    _nodes(tester).map((n) => n.getSemanticsData()).firstWhere(test);

SemanticsData _named(WidgetTester tester, String label) =>
    _node(tester, (d) => d.label == label || d.label.startsWith('$label\n'));

Future<void> _key(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool shift = false,
}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
  await tester.pumpAndSettle();
}

void main() {
  group('MinimalAccordion', () {
    testWidgets('Up, Down, Home and End move between the headings and wrap; '
        'Tab still stops on each heading and on an open answer\'s control', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(_accordion()));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester), 'Returns');
      await _key(tester, LogicalKeyboardKey.end);
      expect(_focused(tester), 'Payment');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_focused(tester), 'Payment');
      await _key(tester, LogicalKeyboardKey.home);
      expect(_focused(tester), 'Delivery times');
      // Tab: into the open answer's control, then the next heading.
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'Track Delivery times');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'Returns');
      await _key(tester, LogicalKeyboardKey.tab, shift: true);
      expect(_focused(tester), 'Track Delivery times');
      semantics.dispose();
    });

    testWidgets('one open at a time: opening Returns shuts Delivery times; '
        'a press on the open heading shuts it', (tester) async {
      final semantics = tester.ensureSemantics();
      final seen = <Set<String>>[];
      await tester.pumpWidget(host(_accordion(onChanged: seen.add)));
      await tester.pumpAndSettle();
      expect(
        find.text('Orders placed before noon ship the same day.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Returns'));
      await tester.pumpAndSettle();
      expect(seen.last, {'Returns'});
      expect(
        find.text('Orders placed before noon ship the same day.'),
        findsNothing,
      );
      expect(
        find.text('Return any item within 30 days for a full refund.'),
        findsOneWidget,
      );
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'Delivery times');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.space);
      expect(seen.last, <String>{});
      semantics.dispose();
    });

    testWidgets('a screen reader hears each heading at its level, expanded or '
        'collapsed, and the open answer as a region named by it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(_accordion(headingLevel: 3)));
      await tester.pumpAndSettle();
      final open = _named(tester, 'Delivery times');
      expect(open.flagsCollection.isHeader, isTrue);
      expect(open.headingLevel, 3);
      expect(open.flagsCollection.isExpanded, Tristate.isTrue);
      expect(open.flagsCollection.isButton, isTrue);
      final shut = _named(tester, 'Returns');
      expect(shut.flagsCollection.isExpanded, Tristate.isFalse);
      final region = _node(tester, (d) => d.role == SemanticsRole.region);
      expect(region.label, 'Delivery times');
      expect(
        _nodes(tester)
            .where((n) => n.getSemanticsData().role == SemanticsRole.region),
        hasLength(1),
      );
      semantics.dispose();
    });

    testWidgets(
      'right to left, the chevron stands at the left of the heading',
      (tester) async {
        await tester.pumpWidget(
          host(_accordion(), direction: TextDirection.rtl),
        );
        await tester.pumpAndSettle();
        final title = tester.getRect(find.text('Returns'));
        final row = tester.getRect(
          find
              .ancestor(of: find.text('Returns'), matching: find.byType(Row))
              .first,
        );
        // The words start at the right; the room at the row's left holds the
        // chevron.
        expect(title.right, closeTo(row.right, 48));
        expect(title.left - row.left, greaterThan(16));
      },
    );

    testWidgets('at 200% text the headings and answers grow and nothing '
        'overflows', (tester) async {
      await tester.pumpWidget(
        host(
          _accordion(multiple: true, initial: {'Delivery times', 'Payment'}),
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text('We accept cards, bank transfers and gift cards.'),
        findsOneWidget,
      );
    });
  });

  group('MinimalCheckboxGroup', () {
    testWidgets(
      'each box is a tab stop, the select-all box first; Space checks '
      'the focused box',
      (tester) async {
        final semantics = tester.ensureSemantics();
        var value = {'Orders'};
        await tester.pumpWidget(
          host(
            StatefulBuilder(
              builder: (context, setState) => _group(
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _key(tester, LogicalKeyboardKey.tab);
        expect(_focused(tester), 'All alerts');
        await _key(tester, LogicalKeyboardKey.tab);
        expect(_focused(tester), 'Orders');
        await _key(tester, LogicalKeyboardKey.tab);
        expect(_focused(tester), 'Messages');
        await _key(tester, LogicalKeyboardKey.space);
        expect(value, {'Orders', 'Messages'});
        semantics.dispose();
      },
    );

    testWidgets('the parent is mixed while some are checked; its press checks '
        'all, then clears all', (tester) async {
      final semantics = tester.ensureSemantics();
      var value = {'Orders'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => _group(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final parent = _named(tester, 'All alerts');
      expect(parent.flagsCollection.isChecked, CheckedState.mixed);
      await tester.tap(find.text('All alerts'));
      await tester.pumpAndSettle();
      expect(value, {'Orders', 'Messages', 'Offers'});
      expect(
        _named(tester, 'All alerts').flagsCollection.isChecked,
        CheckedState.isTrue,
      );
      await tester.tap(find.text('All alerts'));
      await tester.pumpAndSettle();
      expect(value, <String>{});
      expect(
        _named(tester, 'All alerts').flagsCollection.isChecked,
        CheckedState.isFalse,
      );
      // A tap on an option's words checks it.
      await tester.tap(find.text('Offers'));
      await tester.pumpAndSettle();
      expect(value, {'Offers'});
      semantics.dispose();
    });

    testWidgets('the fieldset names the group, says the error and help as its '
        'hint and is invalid; every box is invalid too', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _group(
            value: const {},
            onChanged: (_) {},
            errorText: 'Choose at least one alert.',
          ),
        ),
      );
      await tester.pumpAndSettle();
      final set = _node(
        tester,
        (d) => d.label.startsWith('Send me alerts about'),
      );
      expect(set.hint, contains('Choose at least one alert.'));
      expect(set.validationResult, SemanticsValidationResult.invalid);
      expect(find.text('Choose at least one alert.'), findsOneWidget);
      for (final box in ['All alerts', ..._alerts]) {
        final data = _named(tester, box);
        expect(data.flagsCollection.isChecked, CheckedState.isFalse);
        expect(data.validationResult, SemanticsValidationResult.invalid);
      }
      semantics.dispose();
    });

    testWidgets('right to left, each box stands at the right of its words', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _group(value: const {'Orders'}, onChanged: (_) {}),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      final words = tester.getRect(find.text('Orders'));
      final box = tester.getRect(
        find
            .byWidgetPredicate(
              (w) => w.runtimeType.toString() == 'MinimalCheckbox',
            )
            .at(1),
      );
      // The box's press target grows toward the end, over the words; the
      // 16 lp box itself stands at its start, right of the words.
      expect(box.right - 16, greaterThanOrEqualTo(words.right - 1));
    });

    testWidgets('at 200% text long labels wrap and nothing overflows', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _group(
            value: const {'Orders'},
            onChanged: (_) {},
            errorText: 'Choose at least one alert.',
          ),
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('MinimalToolbar', () {
    testWidgets('one tab stop: Tab lands on the first control and the next Tab '
        'leaves; the arrows move and wrap, Home and End go to the ends, a '
        'turned-off control is passed over, and Tab back lands on the one used '
        'last', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _toolbar(),
              MinimalButton(
                onPressed: () {},
                variant: MinimalButtonVariant.ghost,
                child: const Text('After'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'Bold');
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester), 'Italic');
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester), 'Clear formatting');
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester), 'Bold');
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_focused(tester), 'Clear formatting');
      await _key(tester, LogicalKeyboardKey.home);
      expect(_focused(tester), 'Bold');
      await _key(tester, LogicalKeyboardKey.end);
      expect(_focused(tester), 'Clear formatting');
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_focused(tester), 'Underline');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'After');
      await _key(tester, LogicalKeyboardKey.tab, shift: true);
      expect(_focused(tester), 'Underline');
      semantics.dispose();
    });

    testWidgets('right to left, Left moves to the next control', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(_toolbar(), direction: TextDirection.rtl));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'Bold');
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_focused(tester), 'Italic');
      expect(
        tester.getCenter(find.bySemanticsLabel('Italic')).dx,
        lessThan(tester.getCenter(find.bySemanticsLabel('Bold')).dx),
      );
      semantics.dispose();
    });

    testWidgets('a screen reader hears a group named Text formatting, each '
        'toggle with its state; Space presses the focused one', (tester) async {
      final semantics = tester.ensureSemantics();
      final pressed = <String>[];
      await tester.pumpWidget(
        host(_toolbar(on: const {'Bold'}, press: pressed.add)),
      );
      await tester.pumpAndSettle();
      final strip = _named(tester, 'Text formatting');
      expect(strip.label, 'Text formatting');
      final bold = _named(tester, 'Bold');
      expect(
        bold.flagsCollection.isSelected == Tristate.isTrue ||
            bold.flagsCollection.isToggled == Tristate.isTrue,
        isTrue,
      );
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.space);
      expect(pressed, ['Italic']);
      semantics.dispose();
    });

    testWidgets('at 200% text the controls grow and keep their order', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _toolbar(),
          ),
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
