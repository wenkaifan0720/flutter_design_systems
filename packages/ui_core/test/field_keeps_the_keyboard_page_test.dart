// In a browser with semantics on: a text field keeps the keyboard while a list
// opens, changes and closes beside it. A field loses it as soon as it, or
// anything round it, is taken out of the page, even to be put back. Run with
// `flutter test --platform chrome test/field_keeps_the_keyboard_page_test.dart`;
// the Dart VM has no page and skips it.
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external _Element? querySelector(String selector);
}

extension type _Element._(JSObject _) implements JSObject {
  external bool contains(_Element other);

  external void click();
}

@JS('MutationObserver')
extension type _Observer._(JSObject _) implements JSObject {
  external _Observer(JSFunction onChange);

  external void observe(_Element element, _Watched what);

  external JSArray<_Change> takeRecords();

  external void disconnect();
}

extension type _Watched._(JSObject _) implements JSObject {
  external factory _Watched({bool childList, bool subtree});
}

extension type _Change._(JSObject _) implements JSObject {
  external _Elements get removedNodes;
}

extension type _Elements._(JSObject _) implements JSObject {
  external int get length;

  external _Element item(int index);
}

const _cities = ['Lima', 'Lisbon', 'Oslo'];
const _motion = RawMotion.timed(duration: Duration(milliseconds: 200));

Widget _field(BuildContext context, RawComboboxField field) => SizedBox(
  width: 200,
  child: EditableText(
    controller: field.controller,
    focusNode: field.focusNode,
    style: const TextStyle(fontSize: 14),
    cursorColor: const Color(0xFF000000),
    backgroundCursorColor: const Color(0xFF808080),
    onEditingComplete: field.submit,
  ),
);

Widget _option(BuildContext context, String option, Set<WidgetState> states) =>
    Text(option);

Widget _surface(BuildContext context, Widget list) =>
    ColoredBox(color: const Color(0xFFEEEEEE), child: list);

Widget _combobox() => const RawCombobox<String>(
  options: _cities,
  motion: _motion,
  surfaceBuilder: _surface,
  fieldBuilder: _field,
  optionBuilder: _option,
);

final _parts = <String, Widget>{
  'a combobox': _combobox(),
  'a tag input': RawTagInput<String>(
    values: const ['Rome'],
    onChanged: (values) {},
    options: _cities,
    motion: _motion,
    surfaceBuilder: _surface,
    fieldBuilder: _field,
    optionBuilder: _option,
    tagBuilder: (context, value, tag) => Text(value),
  ),
  'a combobox in a popover': RawPopover(
    anchorBuilder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      builder: (context, states, _) => const Text('Filter'),
    ),
    overlayBuilder: (context, info) => SizedBox(width: 240, child: _combobox()),
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => _document.querySelector('flt-semantics-placeholder')?.click());

  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets('$name keeps the keyboard as its list changes', (tester) async {
      await tester.pumpWidget(harness(Center(child: part)));
      if (find.text('Filter').evaluate().isNotEmpty) {
        await tester.tap(find.text('Filter'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      final host = _document.querySelector('flt-semantics-host')!;
      final input = _document.querySelector('flt-semantics-host input')!;
      var taken = 0;
      void count(JSArray<_Change> changes) {
        for (final change in changes.toDart) {
          for (var i = 0; i < change.removedNodes.length; i++) {
            if (change.removedNodes.item(i).contains(input)) taken++;
          }
        }
      }

      final observer = _Observer(
        ((JSArray<_Change> changes, JSObject _) => count(changes)).toJS,
      )..observe(host, _Watched(childList: true, subtree: true));
      for (final (words, shown) in [
        ('Li', 2),
        ('Lis', 1),
        ('Lisx', 0),
        ('', 3),
      ]) {
        await tester.enterText(find.byType(EditableText), words);
        for (var frame = 0; frame < 12; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          count(observer.takeRecords());
          expect(taken, 0, reason: 'after "$words", frame $frame');
        }
        expect(
          _cities.where((city) => find.text(city).evaluate().isNotEmpty),
          hasLength(shown),
          reason: '"$words"',
        );
      }
      observer.disconnect();
      // The engine and the part leave timers behind with the page.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
