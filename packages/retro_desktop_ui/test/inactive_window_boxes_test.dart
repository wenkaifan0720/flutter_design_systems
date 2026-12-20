import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// A window behind keeps no boxes, as its bar's own rule says: its close
// box stood on a window that could close, front or behind.
void main() {
  for (final active in [true, false]) {
    testWidgets('a ${active ? 'front' : 'back'} window\'s close box', (
      t,
    ) async {
      await t.pumpWidget(
        RetroDesktopApp(
          debugShowCheckedModeBanner: false,
          home: Padding(
            padding: const EdgeInsets.all(10),
            child: RetroDesktopWindowScope(
              active: active,
              compact: true,
              child: RetroDesktopWindow(
                title: const Text('Task details'),
                onClose: () {},
                child: const SizedBox(height: 100),
              ),
            ),
          ),
        ),
      );
      final shown = find.descendant(
        of: find.byType(RetroDesktopWindow),
        matching: find.byWidgetPredicate((w) => w is Visibility && w.visible),
      );
      expect(shown, active ? findsOneWidget : findsNothing);
    });
  }
}
