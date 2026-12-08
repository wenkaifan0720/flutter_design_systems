// A field's first words take Flutter's name, `initialValue`, on the text field and the text area. `initial`, the name
// before 0.8.1, is gone in 1.0.0 (dart fix moves it, test_fixes/renamed_0_8_1.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

Future<String> _shown(WidgetTester tester, Widget field) async {
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      builder: (context, app) =>
          RetroDesktopTheme(data: RetroDesktopThemeData.classic(), child: app!),
      home: Center(child: SizedBox(width: 320, child: field)),
    ),
  );
  await tester.pumpAndSettle();
  return tester.widget<EditableText>(find.byType(EditableText)).controller.text;
}

void main() {
  final fields = <String, Widget Function(String? now)>{
    'text field': (now) => RetroDesktopTextField(initialValue: now),
    'text area': (now) => RetroDesktopTextArea(initialValue: now),
  };
  for (final MapEntry(key: name, value: build) in fields.entries) {
    testWidgets('a $name shows its initialValue', (tester) async {
      expect(await _shown(tester, build('Pepper')), 'Pepper');
    });
    testWidgets('a $name with no initialValue starts empty', (tester) async {
      expect(await _shown(tester, build(null)), '');
    });
  }
}
