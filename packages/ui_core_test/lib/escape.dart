/// Tests for Escape in what a design system's buttons ([testEscapeCloses]) and fields ([testFieldOpensAgain]) open, and in
/// its search field ([testEscapeClearsSearch]).
///
/// ```dart
/// testEscapeCloses(
///   app: (home) => PlannerApp(home: home),
///   parts: {
///     'a select': () => PlannerSelect(
///       options: const ['Hall', 'Garden'],
///       value: 'Hall',
///       onChanged: (_) {},
///     ),
///     'a time field': () => PlannerTimeField(
///       value: const PlannerTime(hour: 9, minute: 30),
///       onChanged: (_) {},
///     ),
///   },
/// );
/// testFieldOpensAgain(
///   app: (home) => PlannerApp(home: home),
///   fields: {
///     'a combobox': () => PlannerCombobox(
///       options: const ['Hall', 'Garden'],
///       onSelected: (_) {},
///     ),
///   },
/// );
/// testEscapeClearsSearch(
///   app: (home) => PlannerApp(home: home),
///   field: (onChanged) => PlannerSearchField(onChanged: onChanged),
/// );
/// ```
library;

import 'dart:async';
import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that Escape closes what a button opens, whether a finger, a mouse or a key pressed the button, and that the
/// button has the focus then.
///
/// A finger and a mouse leave the focus where it was, so a menu that hears Escape only while it has the focus itself
/// stays open. The finger presses on a phone, also while a text field on the page has the focus; the mouse and the key
/// open it in a desktop's window.
///
/// [app] puts a home page in the design system's app. [parts] are what to test, such as a menu, a select, a popover and
/// a date field with their names. In each, the button is the first control that opens something.
void testEscapeCloses({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> parts,
}) {
  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final MapEntry(key: way, value: (platform, window, press))
        in _ways.entries) {
      testWidgets('Escape closes $name that $way opened', (tester) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        final field = FocusNode(debugLabel: 'field');
        addTearDown(field.dispose);
        final typing = press == _fingerWhileTyping;
        Future<Set<String>> show() async {
          await tester.pumpWidget(const SizedBox());
          await _rest(tester);
          await tester.pumpWidget(app(_Page(field: field, part: part())));
          await _rest(tester);
          if (typing) {
            field.requestFocus();
            await _rest(tester);
          }
          return _said(tester);
        }

        var before = await show();
        final controls = _controls(tester);
        TestGesture? hand;
        Offset? button;
        for (final at in controls) {
          if (at != controls.first) before = await show();
          hand = await press(tester, at);
          await _rest(tester);
          if (_said(tester).difference(before).isNotEmpty) {
            button = at;
            break;
          }
          await hand?.removePointer();
        }
        expect(button, isNotNull, reason: 'Nothing in it opens anything.');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _rest(tester);
        expect(
          _said(tester).difference(before),
          isEmpty,
          reason: 'It is still open after Escape.',
        );
        final focus = FocusManager.instance.primaryFocus;
        expect(
          focus is! FocusScopeNode &&
                  focus!.rect.inflate(1).contains(button!) ||
              typing && field.hasPrimaryFocus,
          isTrue,
          reason: 'The focus is not on the button, but on $focus.',
        );
        if (hand != null && press == _mouse) await hand.removePointer();
        await tester.pumpWidget(const SizedBox());
        await _rest(tester);
        semantics.dispose();
      }, variant: TargetPlatformVariant({platform}));
    }
  }
}

/// Tests that a press on a field opens its list again after Escape closed it and left the focus in the field, with a
/// finger and with a mouse.
///
/// A list that opens only as the focus comes stays closed then.
///
/// [app] puts a home page in the design system's app. [fields] are those to type in that open a list, such as a combobox
/// and a tag input, with their names. The press is in the middle of the first text field that a screen reader finds in
/// each, which can reach further than its text.
void testFieldOpensAgain({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> fields,
}) {
  for (final MapEntry(key: name, value: field) in fields.entries) {
    for (final way in ['a finger', 'a mouse']) {
      final (platform, window, press) = _ways[way]!;
      testWidgets('$way opens $name again after Escape', (tester) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          app(Align(alignment: Alignment.topCenter, child: field())),
        );
        await _rest(tester);
        final entry = find.byType(EditableText).first;
        Future<Set<String>> pressed() async {
          final hand = await press(tester, _fieldOf(tester));
          await _rest(tester);
          await hand?.removePointer();
          return _said(tester);
        }

        final open = await pressed();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _rest(tester);
        final list = open.difference(_said(tester));
        expect(list, isNotEmpty, reason: 'Escape closed nothing.');
        expect(
          tester.widget<EditableText>(entry).focusNode.hasFocus,
          isTrue,
          reason: 'The field lost the focus.',
        );
        expect(
          await pressed(),
          containsAll(list),
          reason: 'The press opened nothing.',
        );
        await tester.pumpWidget(const SizedBox());
        await _rest(tester);
        semantics.dispose();
      }, variant: TargetPlatformVariant({platform}));
    }
  }
}

/// Tests that Escape clears a search field, which keeps the focus and says so to `onChanged`, and that with nothing to
/// clear it goes on to what is round the field, such as a dialog. A longer press clears the field and no more.
///
/// [app] puts a home page in the design system's app. [field] is its search field with this `onChanged`.
void testEscapeClearsSearch({
  required Widget Function(Widget home) app,
  required Widget Function(ValueChanged<String> onChanged) field,
}) {
  final computer = TargetPlatformVariant.only(TargetPlatform.windows);

  Future<EditableText> type(WidgetTester tester) async {
    final entry = find.byType(EditableText);
    await tester.enterText(entry, 'oak');
    await _rest(tester);
    return tester.widget<EditableText>(entry);
  }

  void expectCleared(EditableText entry, List<String> heard) {
    expect(
      entry.controller.text,
      isEmpty,
      reason: 'The words are still there.',
    );
    expect(heard, ['oak', ''], reason: 'What onChanged heard.');
    expect(
      entry.focusNode.hasFocus,
      isTrue,
      reason: 'The field lost the focus.',
    );
  }

  void show(WidgetTester tester) {
    tester.view
      ..physicalSize = _desktop
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('Escape clears a search field', (tester) async {
    show(tester);
    final heard = <String>[];
    await tester.pumpWidget(
      app(Align(alignment: Alignment.topCenter, child: field(heard.add))),
    );
    await _rest(tester);
    final entry = await type(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _rest(tester);
    expectCleared(entry, heard);
    await tester.pumpWidget(const SizedBox());
    await _rest(tester);
  }, variant: computer);

  testWidgets('Escape clears a search field before it closes its dialog', (
    tester,
  ) async {
    show(tester);
    final heard = <String>[];
    late NavigatorState navigator;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) {
            navigator = Navigator.of(context);
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await _rest(tester);
    unawaited(
      navigator.push(
        RawDialogRoute<void>(
          pageBuilder: (context, _, _) =>
              Center(child: SizedBox(width: 360, child: field(heard.add))),
        ),
      ),
    );
    await _rest(tester);
    final entry = await type(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await _rest(tester);
    expect(
      find.byType(EditableText),
      findsOneWidget,
      reason: 'The press that cleared the field closed the dialog, too.',
    );
    expectCleared(entry, heard);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _rest(tester);
    expect(
      find.byType(EditableText),
      findsNothing,
      reason: 'The dialog is still open after Escape in the empty field.',
    );
    await tester.pumpWidget(const SizedBox());
    await _rest(tester);
  }, variant: computer);
}

typedef _Press = Future<TestGesture?> Function(WidgetTester tester, Offset at);

const Size _phone = Size(400, 800), _desktop = Size(1200, 900);

const Map<String, (TargetPlatform, Size, _Press)> _ways = {
  'a finger': (TargetPlatform.android, _phone, _finger),
  'a finger, with the focus in a text field,': (
    TargetPlatform.android,
    _phone,
    _fingerWhileTyping,
  ),
  'a mouse': (TargetPlatform.macOS, _desktop, _mouse),
  'a key': (TargetPlatform.macOS, _desktop, _key),
};

Future<TestGesture?> _finger(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  return null;
}

Future<TestGesture?> _fingerWhileTyping(WidgetTester tester, Offset at) =>
    _finger(tester, at);

Future<TestGesture?> _mouse(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: at);
  await mouse.down(at);
  await mouse.up();
  return mouse;
}

Future<TestGesture?> _key(WidgetTester tester, Offset at) async {
  for (var i = 0; i < 24; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus;
    if (focus is! FocusScopeNode && (focus?.rect.contains(at) ?? false)) break;
  }
  await _rest(tester);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  return null;
}

class _Page extends StatelessWidget {
  const _Page({required this.field, required this.part});

  final FocusNode field;
  final Widget part;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(height: 40, child: _Field(field)),
      Expanded(
        child: Align(alignment: Alignment.topCenter, child: part),
      ),
    ],
  );
}

class _Field extends StatefulWidget {
  const _Field(this.node);

  final FocusNode node;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: EditableText(
      controller: _text,
      focusNode: widget.node,
      style: const TextStyle(fontSize: 14),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF000000),
    ),
  );
}

// Where the controls are, first those that say whether they are expanded.
List<Offset> _controls(WidgetTester tester) {
  final expands = <Offset>[], others = <Offset>[];
  _visit(tester, (node, data, rect) {
    if (!data.hasAction(SemanticsAction.tap)) return;
    (data.flagsCollection.isExpanded == Tristate.none ? others : expands).add(
      rect.center,
    );
  });
  return [...expands, ...others];
}

// The middle of the first text field.
Offset _fieldOf(WidgetTester tester) {
  Offset? middle;
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isTextField) middle ??= rect.center;
  });
  expect(middle, isNotNull, reason: 'It has no text field.');
  return middle!;
}

// All that a screen reader finds on the screen.
Set<String> _said(WidgetTester tester) {
  final said = <String>{};
  _visit(tester, (node, data, _) => said.add(data.label));
  return said..remove('');
}

void _visit(
  WidgetTester tester,
  void Function(SemanticsNode node, SemanticsData data, Rect rect) see,
) {
  void visit(SemanticsNode node, Matrix4 above) {
    final transform = node.transform;
    final to = transform == null ? above : above.multiplied(transform);
    if (!node.isMergedIntoParent) {
      final data = node.getSemanticsData();
      if (!data.flagsCollection.isHidden) {
        see(node, data, MatrixUtils.transformRect(to, node.rect));
      }
    }
    node.visitChildren((child) {
      visit(child, to);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root, Matrix4.identity());
  }
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}
