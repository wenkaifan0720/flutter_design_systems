// In a browser: the engine's range input over a part that says increase and
// decrease has the part's name, which Flutter 3.47 writes on the element round
// it only. Run with
// `flutter test --platform chrome test/range_name_page_test.dart`; the
// Dart VM has no page and skips it.
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

@JS('document.querySelector')
external _Element? _query(String selector);

@JS('document.querySelectorAll')
external _Elements _queryAll(String selector);

extension type _Elements._(JSObject _) implements JSObject {
  external int get length;

  external _Element item(int index);
}

extension type _Element._(JSObject _) implements JSObject {
  external String? getAttribute(String name);

  external void click();
}

List<String?> _names() {
  final inputs = _queryAll('flt-semantics input[type="range"]');
  return [
    for (var i = 0; i < inputs.length; i++)
      inputs.item(i).getAttribute('aria-label'),
  ];
}

Future<void> _show(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(harness(Center(child: child)));
  await tester.pump();
  // The page hears of a change once the script is through.
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
}

Widget _rating(String? label) => RawRating(
  value: 2,
  semanticLabel: label,
  onChanged: (_) {},
  itemBuilder: (context, item) => const SizedBox(width: 24, height: 24),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The engine builds its semantics tree once assistive technology asks for
  // it, as a press on its placeholder does; before the test, which would
  // count the engine's hold on semantics as one it left behind.
  setUpAll(() => _query('flt-semantics-placeholder')?.click());

  testWidgets('the range input has the name of its part, also once that '
      'changes', (tester) async {
    await _show(tester, _rating('Rate the guide'));
    expect(_names(), ['Rate the guide']);
    await _show(tester, _rating('Rate the walk'));
    expect(_names(), ['Rate the walk']);
  });

  testWidgets('a range input that comes later, and one that is no part of '
      "ui_core's, have their names too", (tester) async {
    await _show(tester, _rating('First'));
    await _show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _rating('First'),
          _rating('Second'),
          Semantics(
            container: true,
            label: 'Brush size',
            value: '4',
            increasedValue: '5',
            decreasedValue: '3',
            onIncrease: () {},
            onDecrease: () {},
            child: const SizedBox(width: 40, height: 40),
          ),
        ],
      ),
    );
    expect(_names(), unorderedEquals(['First', 'Second', 'Brush size']));
  });
}
