// The theme slots a part hands on by a path a static read cannot follow reach what they style: a context menu's
// rows (down KeycapMenuLayer), the scroll bar's cap (through RawStyleOf.on) and a page title's words.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

const _red = Color(0xFFD0021B);

Widget _app(KeycapThemeData theme, Widget child) => KeycapApp(
  theme: theme,
  darkTheme: theme,
  home: Center(child: child),
);

Color? _ink(WidgetTester tester, String words) => tester
    .widget<RichText>(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText() == words,
      ),
    )
    .text
    .style
    ?.color;

void main() {
  setUpAll(keycapLoadFonts);

  testWidgets('contextMenuStyle reaches the rows', (tester) async {
    final theme = KeycapThemeData.light().copyWith(
      contextMenuStyle: const KeycapStyle(
        foregroundColor: WidgetStatePropertyAll(_red),
      ),
    );
    await tester.pumpWidget(
      _app(
        theme,
        KeycapContextMenu(
          entries: [RawMenuEntry(label: 'Pin', onPressed: () {})],
          child: const SizedBox(width: 200, height: 60, child: Text('Row')),
        ),
      ),
    );
    await tester.tap(find.text('Row'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(_ink(tester, 'Pin'), _red);
  });

  testWidgets('scrollAreaStyle reaches the bar', (tester) async {
    final theme = KeycapThemeData.light().copyWith(
      scrollAreaStyle: const KeycapStyle(
        backgroundColor: WidgetStatePropertyAll(_red),
      ),
    );
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        theme,
        SizedBox(
          width: 300,
          height: 300,
          child: KeycapScrollArea(
            controller: controller,
            child: SingleChildScrollView(
              controller: controller,
              child: const SizedBox(width: 300, height: 3000),
            ),
          ),
        ),
      ),
    );
    controller.jumpTo(200);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final cap = tester.widget<KeycapCap>(
      find.descendant(
        of: find.byType(KeycapScrollArea),
        matching: find.byType(KeycapCap),
      ),
    );
    expect(cap.decoration.top, _red);
  });

  testWidgets('pageTitleStyle reaches the title', (tester) async {
    final theme = KeycapThemeData.light().copyWith(
      pageTitleStyle: const KeycapStyle(
        foregroundColor: WidgetStatePropertyAll(_red),
      ),
    );
    await tester.pumpWidget(_app(theme, const KeycapPageTitle(Text('Notes'))));
    expect(_ink(tester, 'Notes'), _red);
  });
}
