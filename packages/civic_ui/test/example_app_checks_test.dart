// ui_core_test 0.6.0's semantics checks over the example app, Shelf, as a
// screen reader meets it: every control keeps a node of its own (a row's tag,
// a summary row's Change), a field's label is read once, and with a book open
// the rail and the side navigation are still there to take a tap. A phone's
// bar steps away under a pushed page, so its places are read on the list.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/ui_core_test.dart';

import '../example/lib/main.dart';

const _places = ['Books', 'Add', 'Settings'];

Future<void> _open(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shelf = Shelf.sample();
  addTearDown(shelf.dispose);
  await tester.pumpWidget(ShelfApp(shelf: shelf));
  await tester.pumpAndSettle();
}

void _check(WidgetTester tester) {
  final app = tester.element(find.byType(ShelfShell));
  const DesignControlNodesCheck(label: 'Civic').check(app).verify();
  const DesignFieldSemanticsCheck(label: 'Civic').check(app).verify();
}

void main() {
  for (final width in [390.0, 800.0, 1440.0]) {
    testWidgets('each control keeps a node of its own, in every place '
        '(${width.toInt()})', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(tester, width);
      _check(tester);
      const DesignNavigationCheck(label: 'Civic')
          .check(tester.element(find.byType(ShelfShell)), destinations: _places)
          .verify();
      // From a desk's width the first book, Middlemarch, already stands open
      // beside the list; narrower, its row opens it on its own page.
      final beside = find.text('Middlemarch').evaluate().length > 1;
      if (!beside) {
        await tester.tap(find.text('Middlemarch'));
        await tester.pumpAndSettle();
      }
      _check(tester);
      if (width >= 600) {
        const DesignNavigationCheck(label: 'Civic')
            .check(
              tester.element(find.byType(ShelfShell)),
              destinations: _places,
            )
            .verify();
      }
      if (!beside) {
        await tester.tap(find.byIcon(LucideIcons.chevronLeft));
        await tester.pumpAndSettle();
      }
      for (final place in ['Add', 'Settings']) {
        await tester.tap(find.text(place).first);
        await tester.pumpAndSettle();
        _check(tester);
      }
      semantics.dispose();
    });
  }
}
