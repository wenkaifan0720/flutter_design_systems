// What each wayfinding part does: the breadcrumb, the pagination, the
// steps, the page dots, the menu bar and the command palette.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';

void main() {
  testWidgets('a breadcrumb links each place above the current one', (
    tester,
  ) async {
    var back = 0;
    await pumpLacquer(
      tester,
      LacquerBreadcrumb(
        crumbs: [
          LacquerCrumb(label: const Text('Shelves'), onPressed: () => back++),
          const LacquerCrumb(label: Text('Poetry')),
        ],
      ),
    );
    await tester.tap(find.text('Shelves'));
    expect(back, 1);
    expect(
      tester.getSemantics(find.text('Poetry')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('a pagination turns pages and keeps the ends on a phone', (
    tester,
  ) async {
    var page = 3;
    await pumpLacquer(
      tester,
      StatefulBuilder(
        builder: (context, set) => LacquerPagination(
          page: page,
          pageCount: 12,
          onPageChanged: (p) => set(() => page = p),
        ),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('…'), findsOneWidget);
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(page, 2);
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.pumpAndSettle();
    expect(page, 3);
  });

  testWidgets('a pagination shows the neighbours on a desk', (tester) async {
    await pumpLacquer(
      tester,
      LacquerPagination(page: 6, pageCount: 12, onPageChanged: (_) {}),
      width: 1440,
    );
    for (final p in ['1', '5', '6', '7', '12']) {
      expect(find.text(p), findsOneWidget);
    }
    expect(find.text('…'), findsNWidgets(2));
  });

  testWidgets('steps say where the flow stands and check those done', (
    tester,
  ) async {
    await pumpLacquer(
      tester,
      const LacquerStepProgress(
        steps: [Text('Book'), Text('Shelf'), Text('Reminder')],
        currentStep: 1,
      ),
    );
    expect(find.bySemanticsLabel('Shelf, 2 of 3'), findsOneWidget);
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
  });

  testWidgets('page dots take a tap', (tester) async {
    var page = 0;
    await pumpLacquer(
      tester,
      StatefulBuilder(
        builder: (context, set) => LacquerPageDots(
          pageCount: 4,
          page: page,
          onPageChanged: (p) => set(() => page = p),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('3 of 4'));
    await tester.pumpAndSettle();
    expect(page, 2);
  });

  testWidgets('a menu bar opens a menu and runs its item', (tester) async {
    var made = 0;
    await pumpLacquer(
      tester,
      LacquerMenuBar(
        menus: [
          LacquerMenuBarMenu(
            label: const Text('Book'),
            items: [
              LacquerMenuItem(
                label: const Text('New book'),
                shortcut: '⌘N',
                onPressed: () => made++,
              ),
            ],
          ),
          const LacquerMenuBarMenu(label: Text('View'), items: []),
        ],
      ),
      width: 1440,
    );
    await tester.tap(find.text('BOOK'));
    await tester.pumpAndSettle();
    expect(find.text('⌘N'), findsOneWidget);
    await tester.tap(find.text('New book'));
    await tester.pumpAndSettle();
    expect(made, 1);
    expect(find.text('New book'), findsNothing);
  });

  testWidgets('a command palette finds a command and Enter runs it', (
    tester,
  ) async {
    var shelved = 0;
    await pumpLacquer(
      tester,
      Builder(
        builder: (context) => LacquerButton(
          onPressed: () => showLacquerCommandPalette(
            context,
            commands: [
              LacquerCommand(
                label: const Text('New book'),
                group: 'Books',
                onPressed: () {},
              ),
              LacquerCommand(
                label: const Text('Shelve'),
                group: 'Books',
                keywords: const ['file'],
                onPressed: () => shelved++,
              ),
            ],
          ),
          child: const Text('Commands'),
        ),
      ),
    );
    await tester.tap(find.byType(LacquerButton));
    await tester.pumpAndSettle();
    expect(find.text('BOOKS'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'file');
    await tester.pumpAndSettle();
    expect(find.text('New book'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(shelved, 1);
    expect(find.text('Shelve'), findsNothing);
  });
}
