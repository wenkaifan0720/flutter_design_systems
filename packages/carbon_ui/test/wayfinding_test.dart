// What each wayfinding part does: the breadcrumb, the pagination, the
// steps, the page dots, the menu bar and the command palette.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/host.dart';

// The overflow key's name: ui_core's More.
final _more = const DefaultRawWidgetsLocalizations().moreButtonTooltip;

void main() {
  testWidgets('a breadcrumb links each place above the current one', (
    tester,
  ) async {
    var back = 0;
    await pumpCarbon(
      tester,
      CarbonBreadcrumb(
        crumbs: [
          CarbonCrumb(label: 'Shelves', onPressed: () => back++),
          const CarbonCrumb(label: 'Poetry'),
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
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => CarbonPagination(
          page: page,
          pageCount: 12,
          onPageChanged: (p) => set(() => page = p),
        ),
      ),
    );
    // Carbon's PaginationNav, 10 items: 1 to 8, an overflow key, 12.
    expect(find.text('1'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.bySemanticsLabel(_more), findsOneWidget);
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(page, 2);
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.pumpAndSettle();
    expect(page, 3);
  });

  testWidgets('a pagination shows the neighbours on a desk', (tester) async {
    await pumpCarbon(
      tester,
      CarbonPagination(
        page: 6,
        pageCount: 12,
        itemsShown: 7,
        onPageChanged: (_) {},
      ),
      width: 1440,
    );
    // Carbon's getCuts for 7 items at page 6: 1, an overflow, 5 to 7, an
    // overflow, 12.
    for (final p in ['1', '5', '6', '7', '12']) {
      expect(find.text(p), findsOneWidget);
    }
    expect(find.text('4'), findsNothing);
    expect(find.bySemanticsLabel(_more), findsNWidgets(2));
  });

  testWidgets('steps say where the flow stands and check those done', (
    tester,
  ) async {
    await pumpCarbon(
      tester,
      const CarbonStepProgress(
        steps: [Text('Book'), Text('Shelf'), Text('Reminder')],
        currentStep: 1,
      ),
    );
    expect(find.bySemanticsLabel('Shelf, 2 of 3'), findsOneWidget);
    // Carbon's icons: the step done checkmark--outline, the current one
    // incomplete, the one to come circle--dash.
    expect(find.byIcon(CarbonIcons.checkmarkOutline), findsOneWidget);
    expect(find.byIcon(CarbonIcons.incomplete), findsOneWidget);
    expect(find.byIcon(CarbonIcons.circleDash), findsOneWidget);
  });

  testWidgets('page dots take a tap', (tester) async {
    var page = 0;
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => CarbonPageDots(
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
    await pumpCarbon(
      tester,
      CarbonMenuBar(
        menus: [
          CarbonMenuBarMenu(
            label: 'Book',
            items: [
              CarbonMenuItem(
                label: 'New book',
                shortcut: '⌘N',
                onPressed: () => made++,
              ),
            ],
          ),
          const CarbonMenuBarMenu(label: 'View', items: []),
        ],
      ),
      width: 1440,
    );
    await tester.tap(find.text('Book'));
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
    await pumpCarbon(
      tester,
      Builder(
        builder: (context) => CarbonButton(
          onPressed: () => showCarbonCommandPalette(
            context,
            commands: [
              CarbonCommand(
                label: 'New book',
                group: 'Books',
                onPressed: () {},
              ),
              CarbonCommand(
                label: 'Shelve',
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
    await tester.tap(find.byType(CarbonButton));
    await tester.pumpAndSettle();
    expect(find.text('Books'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'file');
    await tester.pumpAndSettle();
    expect(find.text('New book'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(shelved, 1);
    expect(find.text('Shelve'), findsNothing);
  });
}
