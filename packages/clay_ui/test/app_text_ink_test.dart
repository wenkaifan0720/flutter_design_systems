// A bare Text under ClayApp, with no screen round it, is drawn in the
// theme's ink, by day and by night and after the theme changes, as
// CupertinoApp gives WidgetsApp its text style.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _words = 'Kettle on';

Color? _ink(WidgetTester tester) {
  Color? found;
  tester.renderObject<RenderParagraph>(find.text(_words)).text.visitChildren((
    span,
  ) {
    found = span.style?.color;
    return found == null;
  });
  return found;
}

void main() {
  setUpAll(clayLoadFonts);

  testWidgets('a bare Text under ClayApp is drawn in the ink, by day, by '
      'night and after a change', (tester) async {
    for (final b in [Brightness.light, Brightness.dark, Brightness.light]) {
      await tester.pumpWidget(ClayApp(brightness: b, home: const Text(_words)));
      await tester.pumpAndSettle();
      expect(_ink(tester), ClayThemeData.clay(b).colors.text, reason: b.name);
    }
    // An app's own colours, changed in place.
    final own = ClayThemeData.from(
      accent: const Color(0xFF1F6FA8),
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(
      ClayApp(
        brightness: Brightness.dark,
        darkTheme: own,
        home: const Text(_words),
      ),
    );
    await tester.pumpAndSettle();
    expect(_ink(tester), own.colors.text);
  });
}
