// What each wayfinding part does: the breadcrumb, the pagination, the
// steps, the page dots, the menu bar and the command palette.
import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets('a breadcrumb links each place above the current one', (
    tester,
  ) async {
    var back = 0;
    await pumpSketch(
      tester,
      SketchBreadcrumb(
        crumbs: [
          SketchCrumb(label: 'Shelves', onPressed: () => back++),
          const SketchCrumb(label: 'Poetry'),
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
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchPagination(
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
    await pumpSketch(
      tester,
      SketchPagination(page: 6, pageCount: 12, onPageChanged: (_) {}),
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
    await pumpSketch(
      tester,
      const SketchStepProgress(
        steps: ['Book', 'Shelf', 'Reminder'],
        currentStep: 1,
      ),
    );
    expect(find.bySemanticsLabel('Shelf, 2 of 3'), findsOneWidget);
    // The step done is ticked in pencil.
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter.runtimeType.toString() == 'SketchTickPainter',
      ),
      findsOneWidget,
    );
  });

  testWidgets('page dots take a tap', (tester) async {
    var page = 0;
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchPageDots(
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
    await pumpSketch(
      tester,
      SketchMenuBar(
        menus: [
          SketchMenuBarMenu(
            label: 'Book',
            items: [
              SketchMenuItem(
                label: 'New book',
                shortcut: '⌘N',
                onPressed: () => made++,
              ),
            ],
          ),
          const SketchMenuBarMenu(label: 'View', items: []),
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
    await pumpSketch(
      tester,
      Builder(
        builder: (context) => SketchButton(
          onPressed: () => showSketchCommandPalette(
            context,
            commands: [
              SketchCommand(
                label: 'New book',
                group: 'Books',
                onPressed: () {},
              ),
              SketchCommand(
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
    await tester.tap(find.byType(SketchButton));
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
