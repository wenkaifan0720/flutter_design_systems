// In a browser: a design system's own slider (its own semantics, no ui_core
// slider under it) takes the cursor of what is under the engine's range
// input once a part that shows its focus through ui_core is on the page, as
// the slider's own focus drawing is. Run with
// `flutter test --platform chrome test/range_cursor_own_part_page_test.dart`;
// the Dart VM has no page and skips it.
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

class _OwnSlider extends StatefulWidget {
  const _OwnSlider();

  @override
  State<_OwnSlider> createState() => _OwnSliderState();
}

class _OwnSliderState extends State<_OwnSlider> {
  // How a design system's own part shows its focus.
  late final RawFocusShown _focus = RawFocusShown((_) {});

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    value: '40%',
    increasedValue: '50%',
    decreasedValue: '30%',
    onIncrease: () {},
    onDecrease: () {},
    child: Focus(
      onFocusChange: _focus.onFocusChange,
      child: const MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SizedBox(width: 200, height: 40),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => _query('flt-semantics-placeholder')?.click());

  testWidgets('a design system\'s own slider takes the cursor under the '
      'range input', (tester) async {
    await tester.pumpWidget(harness(const Center(child: _OwnSlider())));
    await tester.pump();
    final input = _query('flt-semantics input[type="range"]');
    expect(input, isNotNull, reason: 'the engine lays a range input');
    expect(_styleOf(input!).cursor, _styleOf(input.parentElement!).cursor);
    expect(_styleOf(input).cursor, isNot('default'));
  });
}
