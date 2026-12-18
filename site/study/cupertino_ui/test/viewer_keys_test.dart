// The file viewer's arrows in Cupertino: wherever the focus is in the
// viewer, on the picture or on one of its keys, Arrow Right and Arrow Left
// turn the files the way the words read.
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:stint_cupertino/stint_cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  for (final (dir, first, second) in [
    ('ltr', 'studio-map-v3.png', 'step-free-route.jpg'),
    ('rtl', 'خريطة-الاستوديو-٣.png', 'المسار-الخالي-من-الدرج.jpg'),
  ]) {
    final rtl = dir == 'rtl';
    testWidgets('the arrows turn the files from a key in the viewer ($dir)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        StintCupertino(
          launch: StintLaunch.fromUri(
            Uri.parse('https://stint.example/?page=detail&dir=$dir'),
          ),
          repository: StintRepository(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(first).first);
      await tester.pumpAndSettle();
      Finder title(String name) => find.descendant(
        of: find.byType(CupertinoNavigationBar).last,
        matching: find.text(name),
      );
      expect(title(first), findsOneWidget);
      // Off the picture, onto the next key.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        find.descendant(
          of: find.byElementPredicate((e) => e == focused),
          matching: find.byType(PageView),
        ),
        findsNothing,
      );
      await tester.sendKeyEvent(
        rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
      );
      await tester.pumpAndSettle();
      expect(title(second), findsOneWidget);
      await tester.sendKeyEvent(
        rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
      );
      await tester.pumpAndSettle();
      expect(title(first), findsOneWidget);
    });
  }
}
