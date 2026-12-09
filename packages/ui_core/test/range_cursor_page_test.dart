// In a browser: the engine's range input over a part that says increase and
// decrease takes the cursor of what is under it, where the engine sets the
// part's cursor, instead of the browser's own arrow for an input. Run with
// `flutter test --platform chrome test/range_cursor_page_test.dart`; the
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

@JS('getComputedStyle')
external _Style _styleOf(_Element element);

extension type _Element._(JSObject _) implements JSObject {
  external _Element? get parentElement;

  external void click();
}

extension type _Style._(JSObject _) implements JSObject {
  external String get cursor;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The engine builds its semantics tree once assistive technology asks for
  // it, as a press on its placeholder does; before the test, which would
  // count the engine's hold on semantics as one it left behind.
  setUpAll(() => _query('flt-semantics-placeholder')?.click());

  testWidgets('the range input takes the cursor of what is under it', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: RawRating(
            value: 2,
            onChanged: (_) {},
            itemBuilder: (context, item) =>
                const SizedBox(width: 24, height: 24),
          ),
        ),
      ),
    );
    await tester.pump();
    final input = _query('flt-semantics input[type="range"]');
    expect(input, isNotNull, reason: 'the engine lays a range input');
    final under = input!.parentElement!;
    // A browser's own rule for an input is the arrow ("default"); what is
    // under it has none of its own ("auto"), or the cursor the engine set.
    expect(_styleOf(input).cursor, _styleOf(under).cursor);
    expect(_styleOf(input).cursor, isNot('default'));
  });
}
