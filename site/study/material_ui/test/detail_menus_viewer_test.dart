// Task details in Material: the select menus open at their field's width,
// the file viewer's Remove file is one red text button on a phone and a
// desktop, and the snack bar that offers Undo floats at Material's width on a
// desktop and stays fixed across a phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_material/stint_material.dart';

Future<void> _show(WidgetTester tester, double width) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StintMaterial(
      launch: StintLaunch.fromUri(
        Uri.parse('https://stint.example/?page=detail'),
      ),
      repository: StintRepository(),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _item(WidgetTester tester, String text) => tester.getRect(
  find.ancestor(of: find.text(text).last, matching: find.byType(InkWell)).first,
);

void main() {
  const w = StintWords();
  testWidgets('a phone\'s select menus open at the field\'s width', (
    tester,
  ) async {
    await _show(tester, 390);
    for (final (shown, other) in [
      ('Open studio', 'Field guide'),
      ('High', 'Low'),
    ]) {
      final field = tester.getRect(
        find
            .ancestor(
              of: find.text(shown).first,
              matching: find.byType(InputDecorator),
            )
            .first,
      );
      await tester.tap(find.text(shown).first);
      await tester.pumpAndSettle();
      final item = _item(tester, other);
      expect(item.left, field.left, reason: shown);
      expect(item.right, field.right, reason: shown);
      await tester.tap(find.text(shown).last);
      await tester.pumpAndSettle();
    }
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('Remove file is a red text button; Undo at $width', (
      tester,
    ) async {
      await _show(tester, width);
      await tester.tap(find.text('studio-map-v3.png'));
      await tester.pumpAndSettle();
      final remove = find.ancestor(
        of: find.text(w.removeFile),
        matching: find.byType(TextButton),
      );
      expect(remove, findsOneWidget);
      final error = Theme.of(tester.element(remove)).colorScheme.error;
      expect(
        tester.widget<TextButton>(remove).style!.foregroundColor!.resolve({}),
        error,
      );
      await tester.tap(remove);
      await tester.pumpAndSettle();
      final bar = tester.getRect(
        find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first,
      );
      if (width < 600) {
        expect(bar.width, width);
      } else {
        expect(bar.width, inInclusiveRange(344, 672));
        expect(bar.center.dx, width / 2);
        expect(bar.bottom, lessThan(2400));
      }
    });
  }
}
