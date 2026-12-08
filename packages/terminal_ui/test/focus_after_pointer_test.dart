// The keys' cursor shows after a key only. A dialog or a sheet opened and
// answered with the pointer gives the focus back to the button that opened
// it, and that button draws no cursor; a key then brings it.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart' show TermStateSprings;
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: TermTheme(
    data: TermThemeData.dark(),
    child: Center(child: child),
  ),
);

Finder _button(String label) => find.byWidgetPredicate(
  (w) => w is TermButton && w.label is Text && (w.label as Text).data == label,
);

bool _cursorOn(WidgetTester t, String label) => t
    .widget<TermStateSprings>(
      find.descendant(
        of: _button(label),
        matching: find.byType(TermStateSprings),
      ),
    )
    .focused;

void main() {
  setUpAll(loadFaces);

  testWidgets('a dialog answered with the pointer leaves no cursor on its '
      'opener', (t) async {
    await t.pumpWidget(
      _host(
        Builder(
          builder: (context) => TermButton(
            label: const Text('delete'),
            onPressed: () => showTermDialog<void>(
              context: context,
              builder: (dialog) => TermDialog(
                title: const Text('delete the logs'),
                actions: [
                  TermButton(
                    label: const Text('keep'),
                    onPressed: () => Navigator.of(dialog).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(_button('delete'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    await t.tap(_button('keep'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(_cursorOn(t, 'delete'), isFalse);
    // A key brings it.
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(_cursorOn(t, 'delete'), isTrue);
  });

  testWidgets('a confirmation sheet answered with the pointer leaves no '
      'cursor on its opener', (t) async {
    await t.pumpWidget(
      _host(
        Builder(
          builder: (context) => TermButton(
            label: const Text('deploy'),
            onPressed: () => showTermConfirmDialog(
              context: context,
              title: const Text('deploy'),
              message: const Text('to production'),
              confirmLabel: 'deploy now',
              cancelLabel: 'not yet',
              sheet: true,
            ),
          ),
        ),
      ),
    );
    await t.tap(_button('deploy'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    await t.tap(_button('not yet'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(_cursorOn(t, 'deploy'), isFalse);
  });

  testWidgets('a touch on a phone leaves none either', (t) async {
    await t.pumpWidget(
      _host(
        Builder(
          builder: (context) => TermButton(
            label: const Text('delete'),
            onPressed: () => showTermDialog<void>(
              context: context,
              builder: (dialog) => TermDialog(
                title: const Text('delete the logs'),
                actions: [
                  TermButton(
                    label: const Text('keep'),
                    onPressed: () => Navigator.of(dialog).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(_button('delete'));
    await t.pumpAndSettle();
    await t.tap(_button('keep'));
    await t.pumpAndSettle();
    expect(_cursorOn(t, 'delete'), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
