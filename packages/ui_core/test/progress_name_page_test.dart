// In a browser: a progress bar says its value as its value and not in its name
// as well, where Flutter's engine puts it too. Run with
// `flutter test --platform chrome test/progress_name_page_test.dart`; the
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

extension type _Element._(JSObject _) implements JSObject {
  external String? getAttribute(String name);

  external void click();
}

const _bar = 'flt-semantics[role="progressbar"]';

String? _get(String name) => _query(_bar)?.getAttribute(name);

Future<void> _show(WidgetTester tester, double? value, String label) async {
  await tester.pumpWidget(
    harness(
      Center(
        child: RawProgressSemantics(
          value: value,
          semanticLabel: label,
          child: const SizedBox(width: 90, height: 8),
        ),
      ),
    ),
  );
  await tester.pump();
  // The page hears of a change once the script is through.
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The engine builds its semantics tree once assistive technology asks for
  // it, as a press on its placeholder does; before the test, which would
  // count the engine's hold on semantics as one it left behind.
  setUpAll(() => _query('flt-semantics-placeholder')?.click());

  testWidgets('the name is the label, and the value goes on', (tester) async {
    await _show(tester, 0.25, 'Upload');
    expect(_get('aria-label'), 'Upload');
    expect(_get('aria-valuenow'), '25');
    expect(_get('aria-valuemin'), '0');
    expect(_get('aria-valuemax'), '100');
    await _show(tester, 0.5, 'Upload');
    expect(_get('aria-label'), 'Upload');
    expect(_get('aria-valuenow'), '50');
  });

  testWidgets('a label that ends in the value stays whole', (tester) async {
    await _show(tester, 0.25, 'Part 25');
    expect(_get('aria-label'), 'Part 25');
    expect(_get('aria-valuenow'), '25');
  });

  testWidgets('without a value it is a text', (tester) async {
    await _show(tester, null, 'Upload');
    expect(_query(_bar), isNull);
  });
}
