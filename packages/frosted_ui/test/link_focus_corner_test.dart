// The keyboard's plate round a link's words takes Frosted's smallest corner
// (the theme's extra-small step, 6 in Frosted's own shapes): a square plate
// read as a text selection.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void _open() {}

void main() {
  for (final (name, theme, want) in [
    ('Frosted\'s own corners', FrostedThemeData.opal(), 6.0),
    (
      'a scale of its own',
      FrostedThemeData.opal().copyWith(
        shapeScheme: FrostedThemeData.defaultShapeScheme.copyWith(
          corners: FrostedThemeData.defaultShapeScheme.corners.scaled(1.5),
        ),
      ),
      9.0,
    ),
  ]) {
    testWidgets('a link focused by the keyboard: $name', (t) async {
      await t.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const FrostedScaffold(
            scroll: false,
            body: Center(
              child: FrostedLink(
                'Change these any time in Profile.',
                link: 'Profile',
                onPressed: _open,
              ),
            ),
          ),
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = t.widget<FrostedFocusRing>(
        find.descendant(
          of: find.byType(FrostedLink),
          matching: find.byType(FrostedFocusRing),
        ),
      );
      expect(ring.shown, isTrue);
      expect(ring.radius, want);
    });
  }
}
