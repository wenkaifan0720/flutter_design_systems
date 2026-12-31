import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/relief.dart';

import 'support.dart';

const _places = [
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.home),
    label: 'Today',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.list),
    label: 'Tasks',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.clock),
    label: 'Time',
  ),
];

void _size(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets("a done step's check is relieved to its print", (tester) async {
    for (final day in [false, true]) {
      await tester.pumpWidget(
        host(
          const PolariscopeStepProgress(
            steps: ['Details', 'Team', 'Review'],
            current: 1,
          ),
          day: day,
        ),
      );
      final check = find.byType(PolariscopeIcon).first;
      final key = PolariscopeTheme.of(tester.element(check)).colors.key;
      final relief = tester.widget<Relief>(
        find.ancestor(of: check, matching: find.byType(Relief)).first,
      );
      expect(relief.ground, key, reason: day ? 'day' : 'night');
    }
  });

  testWidgets('the step under way is marked by a dot of ink', (tester) async {
    await tester.pumpWidget(
      host(
        const PolariscopeStepProgress(
          steps: ['Details', 'Team', 'Review'],
          current: 1,
        ),
      ),
    );
    final key = PolariscopeTheme.of(
      tester.element(find.byType(PolariscopeStepProgress)),
    ).colors.key;
    final dots = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(PolariscopeStepProgress),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where((d) {
          final b = d.decoration;
          return b is BoxDecoration &&
              b.shape == BoxShape.circle &&
              b.color == key;
        });
    expect(dots, hasLength(1));
  });

  testWidgets('a rail chooses its place, narrow and extended', (tester) async {
    _size(tester, const Size(1280, 800));
    for (final extended in [false, true]) {
      var place = 0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PolariscopeNavigationRail(
              extended: extended,
              header: const Text('Stint'),
              destinations: _places,
              selectedIndex: place,
              onDestinationSelected: (i) => set(() => place = i),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();
      expect(place, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Tasks\nTab 2 of 3')),
        isSemantics(isSelected: true, isButton: false),
      );
      expect(find.text('Stint'), findsOneWidget);
    }
  });

  testWidgets('the scaffold is a bar on a phone and a sidebar on a desktop', (
    tester,
  ) async {
    for (final (size, wide) in [
      (const Size(390, 844), false),
      (const Size(1280, 800), true),
    ]) {
      _size(tester, size);
      var place = 0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PolariscopeScaffold(
              header: const Text('Stint'),
              destinations: _places,
              selectedIndex: place,
              onDestinationSelected: (i) => set(() => place = i),
              body: Center(child: Text('Page $place')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Stint'), wide ? findsOneWidget : findsNothing);
      await tester.tap(find.text('Time'));
      await tester.pumpAndSettle();
      expect(place, 2);
      expect(find.text('Page 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('an app bar goes back on a pushed page', (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => PolariscopeButton(
            onPressed: () => Navigator.of(context).push(
              PolariscopePageRoute<void>(
                builder: (context) => const Column(
                  children: [PolariscopeAppBar(title: Text('Details'))],
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing);
  });

  testWidgets('breadcrumbs link back; the last is the current page', (
    tester,
  ) async {
    var back = 0;
    await tester.pumpWidget(
      host(
        PolariscopeBreadcrumb(
          crumbs: [
            PolariscopeCrumb(label: 'Projects', onPressed: () => back++),
            const PolariscopeCrumb(label: 'Field guide'),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Projects'));
    expect(back, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Projects')),
      isSemantics(isLink: true),
    );
    expect(
      tester.getSemantics(find.text('Field guide')),
      isSemantics(isSelected: true, hasSelectedState: true),
    );
  });

  testWidgets('pagination moves by page and by step', (tester) async {
    var page = 0;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, set) => PolariscopePagination(
            page: page,
            count: 12,
            onChanged: (p) => set(() => page = p),
          ),
        ),
      ),
    );
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(page, 2);
    await tester.tap(find.byType(PolariscopeIcon).last);
    await tester.pumpAndSettle();
    expect(page, 3);
  });

  testWidgets('pagination fits its row at any text size', (tester) async {
    for (final width in const [320.0, 390.0, 600.0]) {
      for (final scale in const [1.0, 1.5, 2.0]) {
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: PolariscopePagination(
                  page: 47,
                  count: 120,
                  onChanged: (_) {},
                ),
              ),
            ),
            textScale: scale,
          ),
        );
        expect(tester.takeException(), isNull, reason: '$width at $scale');
        if (width == 600) {
          // Room enough: the end pages stay, at any of these sizes.
          expect(find.text('1'), findsOneWidget, reason: '$scale');
          expect(find.text('120'), findsOneWidget, reason: '$scale');
        }
      }
    }
  });

  testWidgets('pagination keeps its end pages as soon as they fit', (
    tester,
  ) async {
    // Widening the room a few pixels at a time, the end pages come in at the
    // first width their row fits, so that row nearly fills it.
    Future<void> check(int count, double scale) async {
      for (var width = 200.0; width <= 800; width += 4) {
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: PolariscopePagination(
                  page: count ~/ 2,
                  count: count,
                  onChanged: (_) {},
                ),
              ),
            ),
            textScale: scale,
          ),
        );
        if (find.text('$count').evaluate().isEmpty) continue;
        final row = tester.getSize(
          find
              .descendant(
                of: find.byType(PolariscopePagination),
                matching: find.byType(Row),
              )
              .first,
        );
        expect(row.width, greaterThan(width - 4), reason: '$count at $scale');
        expect(row.width, lessThanOrEqualTo(width), reason: '$count at $scale');
        return;
      }
      fail('$count at $scale: the end pages never came in');
    }

    for (final count in const [12, 120]) {
      for (final scale in const [1.0, 1.5, 2.0]) {
        await check(count, scale);
      }
    }
  });

  testWidgets('a menu bar opens its menu and runs an item', (tester) async {
    _size(tester, const Size(1280, 800));
    var made = 0;
    await tester.pumpWidget(
      host(
        PolariscopeMenuBar(
          menus: [
            PolariscopeMenuEntry(
              label: 'File',
              children: [
                PolariscopeMenuEntry(
                  label: 'New task',
                  shortcut: 'Ctrl+N',
                  onPressed: () => made++,
                ),
                const PolariscopeMenuEntry.divider(),
                const PolariscopeMenuEntry(label: 'Close'),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    expect(find.text('Ctrl+N'), findsOneWidget);
    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    expect(made, 1);
    expect(find.text('New task'), findsNothing);
  });

  testWidgets('the command palette finds a command and runs it', (
    tester,
  ) async {
    _size(tester, const Size(1280, 800));
    var ran = '';
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => PolariscopeButton(
            onPressed: () => showPolariscopeCommandPalette(
              context,
              commands: [
                PolariscopeCommand(
                  label: 'Start timer',
                  group: 'Time',
                  onPressed: () => ran = 'start',
                ),
                PolariscopeCommand(
                  label: 'New task',
                  group: 'Tasks',
                  onPressed: () => ran = 'new',
                ),
              ],
            ),
            child: const Text('Commands'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Commands'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'new');
    await tester.pumpAndSettle();
    expect(find.text('Start timer'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(ran, 'new');
    expect(find.byType(EditableText), findsNothing);
  });

  testWidgets('steps, rail and bar at 200% text on a phone', (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      host(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeStepProgress(
              steps: ['Details', 'Team', 'Review'],
              current: 1,
            ),
            SizedBox(height: 300, child: _Rail()),
          ],
        ),
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

class _Rail extends StatelessWidget {
  const _Rail();

  @override
  Widget build(BuildContext context) => PolariscopeNavigationRail(
    destinations: _places,
    selectedIndex: 0,
    onDestinationSelected: (_) {},
  );
}
