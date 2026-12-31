// In a browser: the page has a menu with its items, and a screen reader's click
// presses each, also one that is checked or not, for which Flutter's engine
// hears none. Run with
// `flutter test --platform chrome test/menu_roles_page_test.dart`; the Dart VM
// has no page and skips it.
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

_Element? _item(String role, String name) =>
    _query('flt-semantics[role="$role"][aria-label="$name"]');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The engine builds its semantics tree once assistive technology asks for
  // it, as a press on its placeholder does; before the test, which would
  // count the engine's hold on semantics as one it left behind.
  setUpAll(() => _query('flt-semantics-placeholder')?.click());

  testWidgets('a click presses each item of a menu once', (tester) async {
    final pressed = <String>[];
    Widget row(String label, {bool? checked, bool? chosen, bool on = true}) =>
        RawMenuRow(
          onPressed: on ? () => pressed.add(label) : null,
          semanticLabel: label,
          checked: checked,
          semanticSelected: chosen,
          builder: (context, states) =>
              SizedBox(width: 120, height: 32, child: Text(label)),
        );
    await tester.pumpWidget(
      harness(
        Center(
          child: RawPopover(
            arrowKeyNavigation: true,
            semanticLabel: 'More',
            anchorBuilder: (context, anchor) => RawButton(
              onPressed: anchor.toggle,
              builder: (context, states, _) => const Text('Open'),
            ),
            overlayBuilder: (context, info) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row('Rename'),
                row('Wrap', checked: true),
                row('By name', chosen: true),
                row('By date', chosen: false),
                row('By size', chosen: false, on: false),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    // The page hears of a change once the script is through.
    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }

    await settle();
    final menu = _query('flt-semantics[role="menu"]');
    expect(menu?.getAttribute('aria-label'), 'More');
    final owns = menu?.getAttribute('aria-owns') ?? '';
    expect(owns.split(' '), hasLength(5));

    final wrap = _item('menuitemcheckbox', 'Wrap');
    final name = _item('menuitemradio', 'By name');
    final date = _item('menuitemradio', 'By date');
    final size = _item('menuitemradio', 'By size');
    expect(wrap?.getAttribute('aria-checked'), 'true');
    expect(name?.getAttribute('aria-checked'), 'true');
    expect(date?.getAttribute('aria-checked'), 'false');
    expect(size?.getAttribute('aria-disabled'), 'true');

    _item('menuitem', 'Rename')!.click();
    await settle();
    expect(pressed, ['Rename']);
    wrap!.click();
    await settle();
    date!.click();
    await settle();
    size!.click();
    await settle();
    expect(pressed, ['Rename', 'Wrap', 'By date']);
  });
}
