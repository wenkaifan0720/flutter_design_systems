// An app's widget test in a browser: the app shows at once, though its shader never comes
// there, and no timer is left. Run it with `flutter test --platform chrome test/in_browser_test.dart`.
@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() {
  testWidgets('a widget test finds the app at once', (tester) async {
    var saved = 0;
    await tester.pumpWidget(
      AuroraApp(
        home: Center(
          child: GestureDetector(
            onTap: () => saved++,
            child: const Text('Save'),
          ),
        ),
      ),
    );
    expect(tester.binding.sendFramesToEngine, isTrue);
    await tester.tap(find.text('Save'));
    expect(saved, 1);
  });
}
