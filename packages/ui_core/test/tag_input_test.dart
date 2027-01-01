import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

const _fieldKey = ValueKey('field');
const _listKey = ValueKey('list');
const _colours = ['Red', 'Green', 'Blue', 'Black'];

// A host that holds the list, as an app does.
class _Host extends StatefulWidget {
  const _Host({
    this.initial = const [],
    this.maxTags,
    this.disabled,
    this.follows = false,
    this.optionsPadding = EdgeInsets.zero,
  });

  final List<String> initial;
  final int? maxTags;
  final Set<String>? disabled;
  final bool follows;
  final EdgeInsetsGeometry optionsPadding;

  @override
  State<_Host> createState() => _HostState();
}

late _HostState _host;

// Each suggestion's states, as last painted.
final Map<String, Set<WidgetState>> _seen = {};

// What the field last heard of its suggestions: shown or not.
bool? _open;

// The suggestions the open list shows.
List<String> _listed() => [
  for (final c in _colours)
    if (find.text('option $c').evaluate().isNotEmpty) c,
];

// The one suggestion lit among those shown.
String? _litOne() {
  final lit = _listed()
      .where((c) => _seen[c]?.contains(WidgetState.focused) ?? false)
      .toList();
  return lit.length == 1 ? lit.single : null;
}

class _HostState extends State<_Host> {
  late List<String> values = widget.initial;
  final Map<String, bool> focused = {};

  @override
  Widget build(BuildContext context) {
    _host = this;
    return RawTagInput<String>(
      values: values,
      maxTags: widget.maxTags,
      options: _colours,
      isOptionEnabled: widget.disabled == null
          ? null
          : (c) => !widget.disabled!.contains(c),
      highlightFollowsPointer: widget.follows,
      optionsPadding: widget.optionsPadding,
      onCreate: (text) => text.toLowerCase(),
      onChanged: (next) => setState(() => values = next),
      fieldBuilder: (context, field) {
        _open = field.isOpen;
        return plainField(
          key: _fieldKey,
          controller: field.controller,
          focusNode: field.focusNode,
          onSubmitted: field.submit,
          width: 120,
        );
      },
      optionBuilder: (context, option, states) {
        _seen[option] = states;
        return SizedBox(height: 32, child: Text('option $option'));
      },
      surfaceBuilder: (context, list) =>
          KeyedSubtree(key: _listKey, child: list),
      // The bare reference painter: the label and a remove pressable.
      tagBuilder: (context, value, tag) {
        focused[value] = tag.focused;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('tag $value'),
            RawButton(
              onPressed: tag.onDeleted,
              semanticLabel: 'Remove $value',
              // The glyph is not part of the name.
              excludeSemantics: true,
              minimumSize: const Size(44, 44),
              builder: (context, states, _) => const Text('x'),
            ),
          ],
        );
      },
    );
  }
}

// The tags, for the field to lay before its words.
class _InField extends InheritedWidget {
  const _InField({required this.tags, required super.child});

  final List<Widget> tags;

  @override
  bool updateShouldNotify(_InField oldWidget) => true;
}

Widget _page(Widget child) =>
    harness(Align(alignment: Alignment.topLeft, child: child));

// [page] pushed over a home page, as a page an app opens.
Future<void> _pushed(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(harness(const Text('Home')));
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  unawaited(
    navigator.push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => page)),
  );
  await tester.pumpAndSettle();
}

// The system's back: Android's button or gesture.
Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

// Whether the field has the focus.
bool _fieldFocused(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(_fieldKey),
        matching: find.byType(EditableText),
        matchRoot: true,
      ),
    )
    .focusNode
    .hasFocus;

void main() {
  testWidgets('the field hears whether its suggestions show', (tester) async {
    await tester.pumpWidget(_page(const _Host()));
    expect(_open, isFalse);
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(_listed(), isNotEmpty);
    expect(_open, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_listed(), isEmpty);
    expect(_open, isFalse);
  });

  testWidgets('has room round its suggestions, inside what scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(const _Host(optionsPadding: EdgeInsets.all(4))),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byKey(_listKey));
    expect(list.height, _colours.length * 32 + 8);
    expect(
      tester.getTopLeft(find.text('option Red')),
      list.topLeft + const Offset(4, 4),
    );
  });

  testWidgets('suggestions open above the whole field near the bottom, '
      'when below can\'t hold them', (tester) async {
    await tester.pumpWidget(
      harness(
        const Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: EdgeInsets.only(bottom: 48),
            child: SizedBox(width: 280, child: _Host(initial: ['Red'])),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(_fieldKey));
    // Blue and Black: 64 px of suggestions, 48 px below.
    await tester.enterText(find.byKey(_fieldKey), 'bl');
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(RawAutocomplete<Object>));
    expect(
      tester.getRect(find.byKey(_listKey)).bottom,
      closeTo(field.top, 0.1),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    // Down moves from Blue, lit as the list opens, to Black.
    expect(_host.values, ['Red', 'Black']);
  });

  behaviourContract(
    'RawTagInput',
    build: (c) => const Align(
      alignment: Alignment.topLeft,
      child: _Host(initial: ['Red', 'Blue']),
    ),
    node: () => find.byKey(_fieldKey),
    semantics: isSemantics(isTextField: true, isFocusable: true),
    noDisabledState:
        'the field is the look\'s (RawAutocomplete\'s model); RawTagInput '
        'takes no enabled of its own (API review)',
    keyboard: (p) async {
      expect(
        p.tester.getSemantics(find.bySemanticsLabel('Remove Red')),
        isSemantics(isButton: true, hasTapAction: true),
        reason: 'each tag can be removed by name',
      );
      await p.tabInto();
      await p.key(LogicalKeyboardKey.backspace);
      expect(_host.focused['Blue'], isTrue, reason: 'Backspace steps back');
      await p.key(LogicalKeyboardKey.backspace);
      expect(_host.values, ['Red'], reason: 'and again removes the tag');
    },
    rtl: (p) async {
      await p.tabInto();
      await p.key(LogicalKeyboardKey.backspace);
      await p.key(LogicalKeyboardKey.arrowRight);
      expect(
        _host.focused['Red'],
        isTrue,
        reason: 'right to left, Right is back',
      );
    },
  );

  setUp(_seen.clear);

  testWidgets('the suggestions\' keys go round the ends, and on a closed '
      'list only open it', (tester) async {
    await tester.pumpWidget(_page(const _Host()));
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(_listed(), _colours);
    expect(_litOne(), 'Red');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_litOne(), 'Black', reason: 'Up at the first goes round');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_litOne(), 'Red', reason: 'Down at the last goes round');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_litOne(), 'Green');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_listed(), isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_listed(), _colours);
    expect(_litOne(), 'Red', reason: 'Down only opens it, at the first');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_host.values, ['Red']);
  });

  testWidgets('highlightFollowsPointer: the pointer moves the suggestions\' '
      'highlight; the keys go on from there; leaving keeps it', (tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(700, 500));
    addTearDown(mouse.removePointer);
    await tester.pumpWidget(
      _page(const _Host(disabled: {'Black'}, follows: true)),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(_litOne(), 'Red');
    await mouse.moveTo(const Offset(700, 500));
    await mouse.moveTo(tester.getCenter(find.text('option Green')));
    await tester.pump();
    expect(_litOne(), 'Green');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_litOne(), 'Blue');
    await mouse.moveTo(tester.getCenter(find.text('option Black')));
    await tester.pump();
    expect(_litOne(), 'Blue', reason: 'a disabled one never takes it');
    await mouse.moveTo(const Offset(700, 500));
    await tester.pump();
    expect(_litOne(), 'Blue', reason: 'leaving the list keeps it');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_host.values, ['Blue']);
  });

  testWidgets('a disabled suggestion is never added by a comma, Enter or a '
      'paste', (tester) async {
    await tester.pumpWidget(_page(const _Host(disabled: {'Red'})));
    await tester.tap(find.byKey(_fieldKey));
    await tester.enterText(find.byKey(_fieldKey), 'red,');
    await tester.pumpAndSettle();
    expect(_host.values, isEmpty, reason: 'a comma');
    await tester.enterText(find.byKey(_fieldKey), 'Red');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_host.values, isEmpty, reason: 'Enter');
    await tester.enterText(find.byKey(_fieldKey), 'red, green, ');
    await tester.pumpAndSettle();
    expect(_host.values, ['Green'], reason: 'a paste takes the rest');
  });

  testWidgets('a disabled suggestion is passed over and never taken', (
    tester,
  ) async {
    await tester.pumpWidget(_page(const _Host(disabled: {'Red', 'Blue'})));
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(_listed(), _colours);
    expect(_litOne(), 'Green', reason: 'the first that can be taken');
    expect(_seen['Red'], contains(WidgetState.disabled));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_litOne(), 'Black', reason: 'past Blue');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_litOne(), 'Green', reason: 'round the end, past Red');
    await tester.tap(find.text('option Red'));
    await tester.pumpAndSettle();
    expect(_host.values, isEmpty, reason: 'a tap takes no disabled one');
    await tester.enterText(find.byKey(_fieldKey), 'bl');
    await tester.pumpAndSettle();
    expect(_listed(), ['Blue', 'Black']);
    expect(_litOne(), 'Black');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_host.values, ['Black']);
  });

  testWidgets('a suggestion becomes a tag and leaves the suggestions', (
    tester,
  ) async {
    await tester.pumpWidget(_page(const _Host()));
    await tester.tap(find.byKey(_fieldKey));
    await tester.enterText(find.byKey(_fieldKey), 'bl');
    await tester.pumpAndSettle();
    expect(find.text('option Blue'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_host.values, ['Blue']);
    expect(find.text('tag Blue'), findsOneWidget);
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, isEmpty);

    await tester.enterText(find.byKey(_fieldKey), 'bl');
    await tester.pumpAndSettle();
    expect(find.text('option Blue'), findsNothing);
    expect(find.text('option Black'), findsOneWidget);
  });

  testWidgets('the suggestions open from the whole field, tags and all: on '
      'its leading edge, as wide as it', (tester) async {
    await tester.pumpWidget(_page(const _Host(initial: ['Red', 'Green'])));
    await tester.tap(find.byKey(_fieldKey));
    await tester.enterText(find.byKey(_fieldKey), 'bl');
    await tester.pumpAndSettle();
    final whole = tester.getRect(find.byType(RawTagInput<String>));
    final entry = tester.getRect(find.byKey(_fieldKey));
    expect(entry.left, greaterThan(whole.left), reason: 'the tags lead');
    final list = tester.getRect(find.byKey(_listKey));
    expect(list.left, whole.left);
    expect(list.top, whole.bottom);
    expect(list.width, whole.width);
  });

  testWidgets('free text: Enter makes a tag; a paste with commas makes '
      'several', (tester) async {
    await tester.pumpWidget(_page(const _Host()));
    await tester.tap(find.byKey(_fieldKey));
    await tester.enterText(find.byKey(_fieldKey), 'teal');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_host.values, ['teal']);

    await tester.enterText(find.byKey(_fieldKey), 'navy, olive,red, li');
    await tester.pumpAndSettle();
    expect(_host.values, ['teal', 'navy', 'olive', 'Red']);
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, 'li', reason: 'the unfinished part stays');
  });

  testWidgets('Backspace on the empty field steps onto the last tag; '
      'Backspace there removes it and focus goes to the one before', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(const _Host(initial: ['one', 'two', 'three'])),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(_host.focused['three'], isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(_host.focused['two'], isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(_host.values, ['one', 'three']);
    expect(_host.focused['one'], isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasPrimaryFocus, isTrue, reason: 'back to typing');
  });

  testWidgets('each tag is one node a screen reader stops on: it takes the '
      'focus and says so, with no blank node round it', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_page(const _Host(initial: ['one', 'two'])));
    for (final value in ['one', 'two']) {
      final tag = tester.getSemantics(find.text('tag $value'));
      expect(
        tag,
        isSemantics(label: 'tag $value', isFocusable: true, isFocused: false),
      );
      expect(
        tag.parent,
        isNot(isSemantics(label: '', isFocusable: true)),
        reason: 'no blank node round tag $value',
      );
    }
    await tester.tap(find.byKey(_fieldKey));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(
      tester.getSemantics(find.text('tag two')),
      isSemantics(label: 'tag two', isFocusable: true, isFocused: true),
    );
    semantics.dispose();
  });

  group('in a RawInputDecorator, the entry reads the field\'s words', () {
    // What a screen reader reads, node by node in its order: each node's
    // label, its hint, whether it is the text field or invalid, and its own
    // actions' names.
    List<String> walk() {
      final read = <String>[];
      void visit(SemanticsNode n) {
        // A node merged into its parent is read with it.
        if (n.isMergedIntoParent) return;
        final d = n.getSemanticsData();
        final actions = [
          for (final id in d.customSemanticsActionIds ?? const <int>[])
            CustomSemanticsAction.getAction(id)!.label,
        ];
        final text = [
          if (d.label.isNotEmpty) d.label,
          if (d.hint.isNotEmpty) 'hint: ${d.hint}',
          if (d.flagsCollection.isTextField) 'text field',
          if (d.flagsCollection.isButton) 'button',
          if (d.validationResult == SemanticsValidationResult.invalid)
            'invalid',
          for (final a in actions) 'action: $a',
        ];
        if (text.isNotEmpty) read.add(text.join(' | '));
        for (final c in n.debugListChildrenInOrder(
          DebugSemanticsDumpOrder.traversalOrder,
        )) {
          visit(c);
        }
      }

      visit(semanticsOwner().rootSemanticsNode!);
      return read;
    }

    Future<void> pumpField(
      WidgetTester tester,
      List<String> tags, {
      String? error,
      bool decorated = false,
      String? entryLabel,
      bool clearKey = false,
    }) => tester.pumpWidget(
      _page(
        SizedBox(
          width: 360,
          child: RawInputDecorator(
            labelText: 'Colours',
            helperText: 'Pick a few',
            errorText: error,
            builder: (context, parts) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ?parts.label,
                parts.control,
                ?parts.error,
                ?parts.helper,
              ],
            ),
            child: RawTagInput<String>(
              values: tags,
              options: _colours,
              onChanged: (_) {},
              fieldBuilder: (context, field) {
                final text = plainField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  width: 120,
                );
                // A look's entry that is a field of its own: a text field
                // built on a RawInputDecorator, whose node is a boundary.
                final entry = decorated
                    ? RawInputDecorator(
                        labelText: entryLabel,
                        builder: (context, parts) => parts.control,
                        child: text,
                      )
                    : text;
                // A clear key beside the text, inside the entry.
                return clearKey
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          entry,
                          RawButton(
                            onPressed: () {},
                            semanticLabel: 'Clear',
                            excludeSemantics: true,
                            minimumSize: const Size(44, 44),
                            builder: (context, states, _) => const Text('c'),
                          ),
                        ],
                      )
                    : entry;
              },
              optionBuilder: (context, option, states) => Text(option),
              tagBuilder: (context, value, tag) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('tag $value'),
                  RawButton(
                    onPressed: tag.onDeleted,
                    semanticLabel: 'Remove $value',
                    excludeSemantics: true,
                    minimumSize: const Size(44, 44),
                    builder: (context, states, _) => const Text('x'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    List<String> tagged(String value) => [
      'tag $value | action: Remove',
      'Remove $value | button',
    ];

    for (final tags in [
      const <String>[],
      const ['Red'],
      const ['Red', 'Green', 'Blue'],
    ]) {
      testWidgets('${tags.length} tags: the label and the help on the text '
          'entry; each tag its name and its remove action', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpField(tester, tags);
        expect(walk(), [
          for (final t in tags) ...tagged(t),
          'Colours | hint: Pick a few | text field',
        ]);
        semantics.dispose();
      });
    }

    testWidgets('an error: read first in the hint, and the entry invalid', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpField(tester, const ['Red'], error: 'Pick one more');
      expect(walk(), [
        ...tagged('Red'),
        'Colours | hint: Pick one more. Pick a few | text field | invalid',
      ]);
      semantics.dispose();
    });

    for (final tags in [
      const <String>[],
      const ['Red'],
      const ['Red', 'Green', 'Blue'],
    ]) {
      testWidgets('${tags.length} tags, an entry that is a field of its own: '
          'its text field carries the words, with no unnamed text field and '
          'no words apart', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpField(tester, tags, decorated: true);
        expect(walk(), [
          for (final t in tags) ...tagged(t),
          'Colours | hint: Pick a few | text field',
        ]);
        semantics.dispose();
      });

      testWidgets('${tags.length} tags, an entry that is a field of its own, '
          'an error: the text field reads it, invalid', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpField(tester, tags, error: 'Pick one more', decorated: true);
        expect(walk(), [
          for (final t in tags) ...tagged(t),
          'Colours | hint: Pick one more. Pick a few | text field | invalid',
        ]);
        semantics.dispose();
      });
    }

    testWidgets(
      'an entry with a clear key is not merged: the key keeps its '
      'node and its action, the words stay on the text field',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpField(tester, const ['Red'], clearKey: true);
        expect(walk(), [
          ...tagged('Red'),
          'Colours | hint: Pick a few | text field',
          'Clear | button',
        ]);
        // A Mac's text field passes on nothing that is in it.
        final key = tester.getSemantics(find.bySemanticsLabel('Clear'));
        expect(
          key.parent!.flagsCollection.isTextField,
          defaultTargetPlatform != TargetPlatform.macOS,
        );
        semantics.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('an entry that is a field of its own with nothing to say '
        'and holds a clear key reads as one that is not: the words on the '
        'text field, the key apart', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpField(tester, const ['Red'], decorated: true, clearKey: true);
      expect(walk(), [
        ...tagged('Red'),
        'Colours | hint: Pick a few | text field',
        'Clear | button',
      ]);
      semantics.dispose();
    });

    testWidgets('an entry that says the field\'s name itself reads it once', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpField(
        tester,
        const ['Red'],
        decorated: true,
        entryLabel: 'Colours',
      );
      expect(walk(), [
        ...tagged('Red'),
        'Colours | hint: Pick a few | text field',
      ]);
      semantics.dispose();
    });
  });

  group('in a RawInputDecorator, the entry\'s node and its tap reach a '
      'touch target', () {
    const entryKey = ValueKey('entry');
    const roomKey = ValueKey('room');

    // A tag input in a field: tags 44 tall, a text line [line] tall, laid
    // out in a Wrap [pad] in from the field's edges, with [gap] between two lines; [floor] the look's
    // touch target, [lane] the look's own node round the line (as tall as
    // it, more above and below), if any. [lets]: the look has a region that
    // lets a press through round them. [painted]: it paints a box behind them,
    // which a press doesn't go through, with a small button on its corner, and
    // [onBox] is the box's own tap.
    Future<void> pumpField(
      WidgetTester tester,
      List<String> tags, {
      double line = 24,
      double pad = 12,
      double gap = 4,
      Size? floor,
      double? lane,
      bool lets = false,
      bool painted = false,
      VoidCallback? onCleared,
      VoidCallback? onBox,
      List<String>? removed,
    }) {
      Widget entryLine(Widget text) => SizedBox(
        key: entryKey,
        height: line,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: text,
        ),
      );
      final field = RawInputDecorator(
        labelText: 'Colours',
        builder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [?parts.label, parts.control],
        ),
        child: RawTagInput<String>(
          values: tags,
          options: _colours,
          onChanged: (values) =>
              removed?.addAll(tags.where((tag) => !values.contains(tag))),
          fieldBuilder: (context, field) {
            final text = plainField(
              controller: field.controller,
              focusNode: field.focusNode,
              width: 120,
            );
            return entryLine(
              lane == null ? text : _LaneNode(reach: lane, child: text),
            );
          },
          layoutBuilder: (context, tags, entry) {
            final laid = Padding(
              key: roomKey,
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: pad),
              child: Wrap(
                spacing: 4,
                runSpacing: gap,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [...tags, entry],
              ),
            );
            if (painted) {
              final box = ColoredBox(
                color: const Color(0xFFEEEEEE),
                child: Stack(
                  children: [
                    laid,
                    Positioned(
                      left: 0,
                      top: 0,
                      child: RawButton(
                        onPressed: onCleared,
                        semanticLabel: 'Clear',
                        minimumSize: const Size.square(10),
                        builder: (context, states, _) =>
                            const SizedBox.square(dimension: 10),
                      ),
                    ),
                  ],
                ),
              );
              return onBox == null
                  ? box
                  : GestureDetector(onTap: onBox, child: box);
            }
            return lets ? MouseRegion(opaque: false, child: laid) : laid;
          },
          optionBuilder: (context, option, states) => Text(option),
          tagBuilder: (context, value, tag) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('tag $value'),
              RawButton(
                onPressed: tag.onDeleted,
                semanticLabel: 'Remove $value',
                excludeSemantics: true,
                minimumSize: const Size(44, 44),
                builder: (context, states, _) => const Text('x'),
              ),
            ],
          ),
        ),
      );
      return tester.pumpWidget(
        _page(
          SizedBox(
            width: 360,
            child: floor == null
                ? field
                : RawTapTargetScope(
                    targets: RawTapTargets(touch: floor),
                    child: field,
                  ),
          ),
        ),
      );
    }

    // The entry's node, in global units.
    Rect node(WidgetTester tester) {
      final entry = tester.getSemantics(find.byType(EditableText));
      expect(entry.getSemanticsData().label, 'Colours');
      return entry.rect.shift(tester.getTopLeft(find.byKey(entryKey)));
    }

    // All that the layout builder lays out, without the label over it.
    Rect room(WidgetTester tester) => tester.getRect(find.byKey(roomKey));

    Rect tag(WidgetTester tester, String value) => tester.getRect(
      find.ancestor(of: find.text('tag $value'), matching: find.byType(Row)),
    );

    testWidgets('a region round them that lets a press through: the entry has '
        'it once', (tester) async {
      await pumpField(tester, const ['Red'], lets: true);
      final line = tester.getRect(find.byKey(entryKey));
      for (final at in [
        line.center,
        // Under the line, inside the target.
        line.bottomCenter + const Offset(0, 6),
      ]) {
        final met = tester.hitTestOnBinding(at).path.map((hit) => hit.target);
        expect(met.whereType<RenderEditable>(), hasLength(1), reason: '$at');
        await tester.tapAt(at);
        await tester.pumpAndSettle();
        expect(tester.testTextInput.hasAnyClients, isTrue, reason: '$at');
        FocusManager.instance.primaryFocus!.unfocus();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a line lower than the field: the node is as high as the '
        'field, and a tap over or under the line reaches it', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final tags in [
        const <String>[],
        const ['Red'],
      ]) {
        await pumpField(tester, tags);
        final line = tester.getRect(find.byKey(entryKey));
        expect(line.height, 24);
        final reach = node(tester);
        final box = room(tester);
        expect(reach.width, 120, reason: '${tags.length} tags');
        expect(reach.top, box.top, reason: '${tags.length} tags');
        expect(reach.bottom, box.bottom, reason: '${tags.length} tags');
        for (final at in [
          Offset(line.center.dx, box.top + 1),
          Offset(line.center.dx, box.bottom - 1),
        ]) {
          expect(
            tester
                .hitTestOnBinding(at)
                .path
                .any((entry) => entry.target is RenderEditable),
            isTrue,
            reason: '${tags.length} tags, $at',
          );
        }
      }
      semantics.dispose();
    });

    testWidgets('a painted box round them: a tap on its padding reaches the '
        'line, and a tap on its button only the button', (tester) async {
      final semantics = tester.ensureSemantics();
      bool isOnLine(Offset at) => tester
          .hitTestOnBinding(at)
          .path
          .any((entry) => entry.target is RenderEditable);
      for (final (tags, onBox) in [
        (const <String>[], null),
        (const ['Red'], null),
        (const ['Red'], () {}),
      ]) {
        var cleared = 0;
        await pumpField(
          tester,
          tags,
          painted: true,
          onCleared: () => cleared++,
          onBox: onBox,
        );
        final line = tester.getRect(find.byKey(entryKey));
        final box = room(tester);
        expect(node(tester).top, box.top, reason: '${tags.length} tags');
        expect(node(tester).bottom, box.bottom, reason: '${tags.length} tags');
        for (final at in [
          Offset(line.center.dx, box.top + 1),
          Offset(line.center.dx, box.bottom - 1),
        ]) {
          expect(isOnLine(at), isTrue, reason: '${tags.length} tags, $at');
          await tester.tapAt(at);
          await tester.pumpAndSettle();
          expect(tester.testTextInput.hasAnyClients, isTrue, reason: '$at');
          FocusManager.instance.primaryFocus!.unfocus();
          await tester.pumpAndSettle();
        }
        final button = tester.getCenter(find.bySemanticsLabel('Clear'));
        expect(isOnLine(button), isFalse);
        await tester.tapAt(button);
        await tester.pumpAndSettle();
        expect(cleared, 1);
        expect(tester.testTextInput.hasAnyClients, isFalse);
      }
      semantics.dispose();
    });

    testWidgets("a look's own larger target: a 44 line in a 48 floor is 48", (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpField(
        tester,
        const ['Red'],
        line: 44,
        pad: 2,
        floor: const Size.square(48),
      );
      final reach = node(tester);
      expect(reach.height, 48);
      expect(reach.center, tester.getRect(find.byKey(entryKey)).center);
      semantics.dispose();
    });

    testWidgets("a look's own node round the line, higher than it, grows to "
        "the field's height too", (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpField(tester, const ['Red'], lane: 64, pad: 20);
      final reach = node(tester);
      expect(reach.top, room(tester).top);
      expect(reach.bottom, room(tester).bottom);
      semantics.dispose();
    });

    testWidgets('the tags keep their own taps and nodes: the target stops '
        'at them, inside the field', (tester) async {
      final semantics = tester.ensureSemantics();
      final removed = <String>[];
      // A narrow field: the tags fill the first row, the line the second,
      // with little room under it.
      await pumpField(
        tester,
        const ['Red', 'Green', 'Blue'],
        pad: 4,
        removed: removed,
      );
      final line = tester.getRect(find.byKey(entryKey));
      final reach = node(tester);
      for (final value in const ['Red', 'Green', 'Blue']) {
        expect(reach.overlaps(tag(tester, value)), isFalse, reason: value);
      }
      // From the line of tags over it to the field's edge.
      expect(
        reach.top,
        [
          for (final value in const ['Red', 'Green', 'Blue'])
            if (tag(tester, value) case final tag when tag.bottom <= line.top)
              tag.bottom,
        ].reduce(math.max),
      );
      expect(reach.bottom, room(tester).bottom);
      await tester.tap(find.bySemanticsLabel('Remove Blue'));
      await tester.pump();
      expect(removed, ['Blue']);
      semantics.dispose();
    });

    testWidgets(
      'under a line of tags the node is as high as the field with one '
      'line, and at least a touch target',
      (tester) async {
        final semantics = tester.ensureSemantics();
        for (final (pad, least, over) in const [
          (4.0, 24.0, 4.0),
          // A line that is a field of its own, under the tags.
          (0.0, 24.0, 0.0),
          // As high as a finger needs, towards the tags too.
          (4.0, 36.0, 8.0),
          // Up to the tags at most.
          (4.0, 48.0, 12.0),
        ]) {
          final reason = '$pad round the lines, a target of $least';
          await pumpField(
            tester,
            const ['Red', 'Green'],
            pad: pad,
            gap: 12,
            floor: Size.square(least),
          );
          final line = tester.getRect(find.byKey(entryKey));
          final reach = node(tester);
          expect(line.top - reach.top, over, reason: reason);
          expect(reach.bottom, room(tester).bottom, reason: reason);
          // Without a tag it reaches both edges.
          await pumpField(
            tester,
            const [],
            pad: pad,
            floor: Size.square(least),
          );
          expect(node(tester).height, room(tester).height, reason: reason);
        }
        semantics.dispose();
      },
    );
  });

  // Merged into the text field, they would be a part of its name and couldn't be
  // removed.
  testWidgets('tags that a design lays in its field keep their actions while '
      'the field shows an error', (tester) async {
    for (final error in [null, 'Too many']) {
      await tester.pumpWidget(
        _page(
          RawInputDecorator(
            labelText: 'Colours',
            errorText: error,
            builder: (context, parts) => parts.control,
            child: RawTagInput<String>(
              values: const ['Red', 'Blue'],
              onChanged: (_) {},
              layoutBuilder: (context, tags, entry) =>
                  _InField(tags: tags, child: entry),
              fieldBuilder: (context, field) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...context
                      .dependOnInheritedWidgetOfExactType<_InField>()!
                      .tags,
                  plainField(
                    controller: field.controller,
                    focusNode: field.focusNode,
                    width: 120,
                  ),
                ],
              ),
              optionBuilder: (context, option, states) => Text(option),
              tagBuilder: (context, value, tag) => Text(value),
            ),
          ),
        ),
      );
      for (final name in ['Red', 'Blue']) {
        final tag = tester.getSemantics(find.text(name));
        expect(tag.isMergedIntoParent, isFalse);
        expect(tag.label, name);
        expect(tag.getSemanticsData().customSemanticsActionIds, hasLength(1));
      }
      final entry = tester.getSemantics(find.byType(EditableText));
      expect(entry.label, 'Colours');
      expect(entry.hint, error ?? '');
    }
  });

  testWidgets(
    'the text field keeps the keyboard as a field comes round the tag '
    'input',
    (tester) async {
      final input = GlobalKey();
      Widget page(String? error) {
        final tags = KeyedSubtree(
          key: input,
          child: const _Host(initial: ['red']),
        );
        return _page(
          error == null
              ? tags
              : RawInputDecorator(
                  errorText: error,
                  builder: (context, parts) => parts.control,
                  child: tags,
                ),
        );
      }

      await tester.pumpWidget(page(null));
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      final text = tester.state(find.byType(EditableText));
      for (final error in ['Too many', null]) {
        await tester.pumpWidget(page(error));
        await tester.pump();
        expect(tester.state(find.byType(EditableText)), text);
        expect(tester.testTextInput.isVisible, isTrue);
      }
    },
  );

  testWidgets('the field\'s node is its frame, not the words or tags beside '
      'it', (tester) async {
    final semantics = tester.ensureSemantics();
    const frame = ValueKey('frame');
    await tester.pumpWidget(
      _page(
        RawTagInput<String>(
          values: const ['Red'],
          options: _colours,
          onChanged: (_) {},
          fieldBuilder: (context, field) => SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Colours'),
                SizedBox(
                  key: frame,
                  height: 48,
                  child: plainField(
                    controller: field.controller,
                    focusNode: field.focusNode,
                  ),
                ),
                const Text('Pick a few'),
              ],
            ),
          ),
          optionBuilder: (context, option, states) => Text(option),
          tagBuilder: (context, value, tag) => Text('tag $value'),
        ),
      ),
    );
    final node = textFieldNode();
    expect(node.rect.size, tester.getSize(find.byKey(frame)));
    expect(node.label, isEmpty);
    expect(find.bySemanticsLabel('Colours'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('without a field round it, a text field alone is as high as the '
      'tag input for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    const room = ValueKey('room');
    await tester.pumpWidget(
      _page(
        RawTagInput<String>(
          values: const [],
          options: _colours,
          onChanged: (_) {},
          semanticLabel: 'Colours',
          layoutBuilder: (context, tags, field) => Container(
            key: room,
            width: 300,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(border: Border.all(width: 4)),
            child: field,
          ),
          fieldBuilder: (context, field) => Semantics(
            label: 'Colours',
            child: plainField(
              controller: field.controller,
              focusNode: field.focusNode,
            ),
          ),
          optionBuilder: (context, option, states) => Text(option),
          tagBuilder: (context, value, tag) => Text('tag $value'),
        ),
      ),
    );
    final node = textFieldNode();
    expect(node.rect.height, tester.getSize(find.byKey(room)).height);
    expect(node.label, 'Colours');
    semantics.dispose();
  });

  group('withRemoveTarget', () {
    const tags = ['One', 'Two', 'Three'];
    final removed = <List<String>>[];
    var hovered = 0, pressed = 0;
    Future<void> show(
      WidgetTester tester, {
      TextDirection direction = TextDirection.ltr,
      Size? minSize,
    }) async {
      removed.clear();
      hovered = pressed = 0;
      await tester.pumpWidget(
        _page(
          Directionality(
            textDirection: direction,
            child: RawTapTargetScope(
              targets: RawTapTargets.material,
              child: SizedBox(
                width: 260,
                child: RawTagInput<String>(
                  values: tags,
                  onChanged: removed.add,
                  fieldBuilder: (context, field) => EditableText(
                    controller: field.controller,
                    focusNode: field.focusNode,
                    style: const TextStyle(fontSize: 14),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF000000),
                  ),
                  tagBuilder: (context, value, tag) => tag.withRemoveTarget(
                    SizedBox(
                      key: ValueKey(value),
                      width: 90,
                      height: 20,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: MouseRegion(
                          onEnter: (_) => hovered++,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              pressed++;
                              tag.onDeleted();
                            },
                            child: const SizedBox.square(dimension: 14),
                          ),
                        ),
                      ),
                    ),
                    minSize: minSize,
                  ),
                  optionBuilder: (context, option, states) => Text(option),
                  surfaceBuilder: (context, list) => list,
                  layoutBuilder: (context, tags, field) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: RawChipGroup(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ...tags,
                        SizedBox(width: 220, child: field),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Rect place(WidgetTester tester, String tag) =>
        tester.getRect(find.byKey(ValueKey(tag)));

    // The tag that a press at [spot] removes, or null.
    Future<String?> gone(WidgetTester tester, Offset spot) async {
      removed.clear();
      await tester.tapAt(spot);
      await tester.pump();
      if (removed.isEmpty) return null;
      expect(removed, hasLength(1));
      return tags.singleWhere((tag) => !removed.single.contains(tag));
    }

    for (final direction in TextDirection.values) {
      testWidgets('${direction.name}: the end of a tag removes it, and not its '
          'start', (tester) async {
        await show(tester, direction: direction);
        final into = direction == TextDirection.ltr ? -1.0 : 1.0;
        for (final tag in tags) {
          final box = place(tester, tag);
          final end = into < 0 ? box.right : box.left;
          for (final (way, expected) in [(1, tag), (47, tag), (49, null)]) {
            expect(
              await gone(tester, Offset(end + way * into, box.center.dy)),
              expected,
              reason: '$way px from the end of $tag',
            );
          }
        }
      });

      testWidgets('${direction.name}: a press above or below a tag is for the '
          'nearest one', (tester) async {
        await show(tester, direction: direction);
        final into = direction == TextDirection.ltr ? -1.0 : 1.0;
        final one = place(tester, 'One');
        final x = (into < 0 ? one.right : one.left) + 20 * into;
        for (final (y, expected) in [
          (one.top - 15, null),
          (one.top - 13, 'One'),
          (one.bottom + 2, 'One'),
          // As near to both.
          (one.bottom + 3, null),
          (one.bottom + 4, 'Three'),
          // The text takes the space up to the tags.
          (place(tester, 'Three').bottom + 1, null),
        ]) {
          expect(
            await gone(tester, Offset(x, y)),
            expected,
            reason: '${y - one.top} px from the top of the first tag',
          );
        }
        // Nothing stands below the second one.
        final two = place(tester, 'Two');
        final past = (into < 0 ? two.right : two.left) + 20 * into;
        expect(await gone(tester, Offset(past, two.bottom + 13)), 'Two');
        expect(await gone(tester, Offset(past, two.bottom + 15)), null);
      });
    }

    testWidgets('it takes no space, and minSize sets another size', (
      tester,
    ) async {
      await show(tester, minSize: const Size(40, 24));
      final one = place(tester, 'One');
      expect(one.size, const Size(90, 20));
      expect(place(tester, 'Two').left - one.right, 6);
      expect(place(tester, 'Three').top - one.bottom, 6);
      final x = one.right - 20;
      expect(await gone(tester, Offset(x, one.top - 1)), 'One');
      expect(await gone(tester, Offset(x, one.top - 3)), null);
      expect(await gone(tester, one.centerRight - const Offset(41, 0)), null);
    });

    testWidgets('the button in the tag keeps its press and its hover', (
      tester,
    ) async {
      await show(tester);
      final button = place(tester, 'One').centerRight - const Offset(7, 0);
      await tester.tapAt(button);
      await tester.pump();
      expect((pressed, removed.length), (1, 1));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(button);
      await tester.pump();
      expect(hovered, 1);
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      await mouse.removePointer();
    });
  });

  testWidgets('right to left: Right is back', (tester) async {
    await tester.pumpWidget(
      harness(
        const Align(
          alignment: Alignment.topRight,
          child: _Host(initial: ['a', 'b']),
        ),
        textDirection: TextDirection.rtl,
      ),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_host.focused['b'], isTrue);
  });

  testWidgets('maxTags refuses more; the remove control and the screen '
      'reader action remove', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_page(const _Host(initial: ['x'], maxTags: 2)));
    await tester.tap(find.byKey(_fieldKey));
    await tester.enterText(find.byKey(_fieldKey), 'y, z, ');
    await tester.pumpAndSettle();
    expect(_host.values, ['x', 'y']);

    await tester.tap(find.bySemanticsLabel('Remove x'));
    await tester.pumpAndSettle();
    expect(_host.values, ['y']);

    final node = tester.getSemantics(find.text('tag y'));
    final owner = semanticsOwner();
    final remove = node.getSemanticsData().customSemanticsActionIds!.single;
    owner.performAction(node.id, SemanticsAction.customAction, remove);
    await tester.pumpAndSettle();
    expect(_host.values, isEmpty);
    semantics.dispose();
  });

  testWidgets(
    "Android's back closes the open list, focus staying in the field and the "
    'page staying; the next back pops the page',
    (tester) async {
      await _pushed(
        tester,
        const Align(alignment: Alignment.topLeft, child: _Host()),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      expect(_listed(), _colours);
      await _back(tester);
      expect(_listed(), isEmpty, reason: 'the back closed the list');
      expect(find.byKey(_fieldKey), findsOneWidget, reason: 'the page stays');
      expect(_fieldFocused(tester), isTrue);
      await _back(tester);
      expect(find.byKey(_fieldKey), findsNothing);
      expect(find.text('Home'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'focus given back to the field by a closing popover opens no list',
    (tester) async {
      final popover = MenuController();
      await _pushed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Host(),
              RawPopover(
                controller: popover,
                anchorBuilder: (context, anchor) => RawButton(
                  onPressed: anchor.toggle,
                  builder: (context, states, _) => const Text('Filter'),
                ),
                overlayBuilder: (context, info) => RawButton(
                  onPressed: info.close,
                  builder: (context, states, _) =>
                      const Text('Clear', key: ValueKey('item')),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      expect(_listed(), _colours);
      popover.open();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('item')), findsOneWidget);
      await _back(tester);
      expect(find.byKey(const ValueKey('item')), findsNothing);
      expect(_fieldFocused(tester), isTrue, reason: 'given back to the field');
      expect(_listed(), isEmpty, reason: 'the user did not give it');
      await _back(tester);
      expect(find.text('Home'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

// A look's own node round its text line (Frosted's lane): as wide as the
// line, [reach] tall about its middle.
class _LaneNode extends SingleChildRenderObjectWidget {
  const _LaneNode({required this.reach, required super.child});

  final double reach;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLaneNode(reach);
}

class _RenderLaneNode extends RenderProxyBox {
  _RenderLaneNode(this.reach);

  final double reach;

  @override
  Rect get semanticBounds {
    final grow = (reach - size.height) / 2;
    return Rect.fromLTRB(0, -grow, size.width, size.height + grow);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }
}
