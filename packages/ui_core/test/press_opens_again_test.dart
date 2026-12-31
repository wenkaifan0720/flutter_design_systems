// The list of a combobox and of a tag input, closed while the field keeps the
// focus: a press on the field opens it again.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _field = ValueKey('field');
const _cities = ['Lima', 'Lisbon', 'Oslo'];

Widget _entry(RawComboboxField field) => plainField(
  key: _field,
  controller: field.controller,
  focusNode: field.focusNode,
  onSubmitted: field.submit,
);

final Map<String, Widget Function(FocusNode focus)> _lists = {
  'combobox': (focus) => RawCombobox<String>(
    options: _cities,
    focusNode: focus,
    fieldBuilder: (context, field) => _entry(field),
    optionBuilder: (context, city, _) =>
        SizedBox(height: 40, child: Text(city)),
  ),
  'tag input': (focus) => RawTagInput<String>(
    values: const [],
    options: _cities,
    focusNode: focus,
    onChanged: (_) {},
    fieldBuilder: (context, field) => _entry(field),
    tagBuilder: (context, city, _) => Text('tag $city'),
    optionBuilder: (context, city, _) =>
        SizedBox(height: 40, child: Text(city)),
  ),
};

bool get _isOpen => find.text('Oslo').evaluate().isNotEmpty;

void main() {
  for (final MapEntry(key: name, value: build) in _lists.entries) {
    // Shows it with the focus in its field and its list closed by Escape.
    Future<FocusNode> closed(WidgetTester tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        harness(Align(alignment: Alignment.topCenter, child: build(focus))),
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(_isOpen, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_isOpen, isFalse);
      expect(focus.hasFocus, isTrue);
      return focus;
    }

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('$name: a press of a ${kind.name} opens it after Escape, '
          'and another leaves it open', (tester) async {
        final focus = await closed(tester);
        for (var i = 0; i < 2; i++) {
          await tester.tap(find.byKey(_field), kind: kind);
          await tester.pumpAndSettle();
          expect(_isOpen, isTrue);
          expect(focus.hasFocus, isTrue);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_isOpen, isFalse);
      });
    }

    testWidgets('$name: what is no press leaves it closed: a drag, a long '
        'press, the second button', (tester) async {
      await closed(tester);
      await tester.drag(find.byKey(_field), const Offset(60, 0));
      await tester.pumpAndSettle();
      expect(_isOpen, isFalse);
      await tester.longPress(find.byKey(_field));
      await tester.pumpAndSettle();
      expect(_isOpen, isFalse);
      await tester.tap(
        find.byKey(_field),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(_isOpen, isFalse);
    });

    testWidgets('$name: a held mouse button opens it as it comes up', (
      tester,
    ) async {
      await closed(tester);
      final mouse = await tester.startGesture(
        tester.getCenter(find.byKey(_field)),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(_isOpen, isFalse);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_isOpen, isTrue);
    });
  }

  testWidgets('tag input: a press beside the entry opens it, one on a tag does '
      'not', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topCenter,
          child: RawTagInput<String>(
            values: const ['Lima'],
            options: _cities,
            focusNode: focus,
            onChanged: (_) {},
            fieldBuilder: (context, field) => _entry(field),
            tagBuilder: (context, city, _) => Text('tag $city'),
            optionBuilder: (context, city, _) =>
                SizedBox(height: 40, child: Text(city)),
            layoutBuilder: (context, tags, field) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: focus.requestFocus,
              child: SizedBox(
                key: const ValueKey('box'),
                width: 400,
                height: 40,
                child: Row(
                  children: [
                    ...tags,
                    SizedBox(width: 40, child: field),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final end = tester.getRect(find.byKey(const ValueKey('box'))).centerRight;
    await tester.tapAt(end - const Offset(20, 0));
    await tester.pumpAndSettle();
    expect(_isOpen, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_isOpen, isFalse);
    await tester.tap(find.text('tag Lima'));
    await tester.pumpAndSettle();
    expect(_isOpen, isFalse);
    expect(focus.hasFocus, isTrue);
    await tester.tapAt(end - const Offset(20, 0));
    await tester.pumpAndSettle();
    expect(_isOpen, isTrue);
  });

  testWidgets('combobox: a press opens it after a choice', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topCenter,
          child: _lists['combobox']!(focus),
        ),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lisbon'));
    await tester.pumpAndSettle();
    expect(_isOpen, isFalse);
    expect(focus.hasFocus, isTrue);
    await tester.tap(find.byKey(_field));
    await tester.pumpAndSettle();
    expect(_isOpen, isTrue);
  });
}
