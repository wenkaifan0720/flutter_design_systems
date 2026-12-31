// The sheets and the places on their own: a bottom sheet stands on a
// phone's navigation bar, covers a screen's footer and is the dialog on a
// desk, whatever the width of the pane it is opened from; the side sheet; the
// action sheet; the bar, rail and side column of places. Buttons are found
// by what a screen reader hears, not by their painted capitals.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';
import 'support/plain_page.dart';

const _places = [
  LacquerDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Books')),
  LacquerDestination(icon: Icon(LucideIcons.library), label: Text('Shelves')),
  LacquerDestination(icon: Icon(LucideIcons.settings), label: Text('Settings')),
];

Future<void> _shell(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: lacquerPages,
      builder: (context, child) => LacquerHost(child: child!),
      home: LacquerScaffold(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: Builder(
          builder: (context) => Center(
            child: LacquerButton(
              onPressed: () => showLacquerBottomSheet<void>(
                context: context,
                title: const Text('Move to shelf'),
                builder: (context) => const Text('Poetry'),
              ),
              child: const Text('Move'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a bottom sheet covers the bottom bar on a phone', (
    tester,
  ) async {
    await _shell(tester, 390);
    await tester.tap(find.bySemanticsLabel('Move'));
    await tester.pumpAndSettle();
    expect(find.byType(LacquerSheet), findsOneWidget);
    expect(find.byType(LacquerDialog), findsNothing);
    // It ends with the screen, and the places are under it.
    final sheet = tester.getRect(find.byType(LacquerSheet));
    final place = tester.getRect(find.text('Shelves').last);
    expect(sheet.bottom, 844);
    expect(sheet.top, lessThan(place.top));
  });

  testWidgets("with no bar a bottom sheet stands on the screen's foot", (
    tester,
  ) async {
    await pumpLacquer(
      tester,
      Builder(
        builder: (context) => LacquerButton(
          onPressed: () => showLacquerBottomSheet<void>(
            context: context,
            title: const Text('Move to shelf'),
            builder: (context) => const Text('Poetry'),
          ),
          child: const Text('Move'),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Move'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(LacquerSheet)).bottom, 844);
  });

  testWidgets("a bottom sheet covers a screen's footer", (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: lacquerPages,
        builder: (context, child) => LacquerHost(child: child!),
        home: Builder(
          builder: (context) => LacquerScreen(
            body: LacquerButton(
              onPressed: () => showLacquerBottomSheet<void>(
                context: context,
                title: const Text('Move to shelf'),
                builder: (context) => const Text('Poetry'),
              ),
              child: const Text('Move'),
            ),
            footer: LacquerButton.primary(
              onPressed: () {},
              child: const Text('Save book'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final save = tester.getRect(find.bySemanticsLabel('Save book'));
    await tester.tap(find.bySemanticsLabel('Move'));
    await tester.pumpAndSettle();
    // The footer is the page's, under the barrier: the sheet comes down
    // over it to the screen's foot.
    final sheet = tester.getRect(find.byType(LacquerSheet));
    expect(sheet.bottom, 844);
    expect(sheet.top, lessThan(save.top));
  });

  testWidgets('a bottom sheet stands in the middle of a desk', (tester) async {
    await _shell(tester, 1440);
    await tester.tap(find.bySemanticsLabel('Move'));
    await tester.pumpAndSettle();
    final window = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(
      tester.getCenter(find.byType(LacquerSheet)),
      offsetMoreOrLessEquals(window.center(Offset.zero), epsilon: 2),
    );
    expect(find.text('Poetry'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(LacquerSheet), findsNothing);
  });

  testWidgets(
    'on a desk a bottom sheet opened from a narrow pane stands in the middle',
    (tester) async {
      // A page in a desk's pane sees the pane's width; the sheet stands over
      // the whole window, which decides.
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: lacquerPages,
          builder: (context, child) => LacquerHost(child: child!),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(size: const Size(500, 900)),
              child: Builder(
                builder: (context) => Center(
                  child: LacquerButton(
                    onPressed: () => showLacquerBottomSheet<void>(
                      context: context,
                      title: const Text('Move to shelf'),
                      builder: (context) => const Text('Poetry'),
                    ),
                    child: const Text('Move'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Move'));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.byType(LacquerSheet)),
        offsetMoreOrLessEquals(const Offset(720, 450), epsilon: 1),
      );
    },
  );

  testWidgets('a side sheet slides in at the end and closes', (tester) async {
    await pumpLacquer(
      tester,
      Builder(
        builder: (context) => LacquerButton(
          onPressed: () => showLacquerSideSheet<void>(
            context: context,
            title: const Text('Filters'),
            builder: (context) => const Text('Every shelf'),
          ),
          child: const Text('Open filters'),
        ),
      ),
      width: 1024,
    );
    await tester.tap(find.bySemanticsLabel('Open filters'));
    await tester.pumpAndSettle();
    expect(find.text('Every shelf'), findsOneWidget);
    expect(tester.getRect(find.text('Every shelf')).left, greaterThan(600));
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Every shelf'), findsNothing);
  });

  testWidgets('an action sheet gives back the action chosen', (tester) async {
    String? chosen;
    await pumpLacquer(
      tester,
      Builder(
        builder: (context) => LacquerButton(
          onPressed: () async => chosen = await showLacquerActionSheet<String>(
            context: context,
            title: const Text('Orlando'),
            actions: const [
              LacquerSheetAction(label: Text('Move to shelf'), value: 'move'),
              LacquerSheetAction(
                label: Text('Remove'),
                value: 'remove',
                isDestructiveAction: true,
              ),
            ],
          ),
          child: const Text('Actions'),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Actions'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Orlando'), findsWidgets);
    expect(find.bySemanticsLabel('Cancel'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Remove'));
    await tester.pumpAndSettle();
    expect(chosen, 'remove');
  });

  testWidgets('an action sheet gives back null on Cancel', (tester) async {
    var answered = false;
    String? chosen = 'unset';
    await pumpLacquer(
      tester,
      Builder(
        builder: (context) => LacquerButton(
          onPressed: () async {
            chosen = await showLacquerActionSheet<String>(
              context: context,
              actions: const [
                LacquerSheetAction(label: Text('Move'), value: 'move'),
              ],
            );
            answered = true;
          },
          child: const Text('Actions'),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Cancel'));
    await tester.pumpAndSettle();
    expect(answered, isTrue);
    expect(chosen, isNull);
  });

  testWidgets('the bar, rail and side column choose a place', (tester) async {
    for (final build in <Widget Function(ValueChanged<int>)>[
      (on) => LacquerNavigationBar(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: on,
      ),
      (on) => SizedBox(
        height: 400,
        child: LacquerNavigationRail(
          destinations: _places,
          selectedIndex: 0,
          onDestinationSelected: on,
        ),
      ),
      (on) => SizedBox(
        height: 400,
        child: LacquerNavigationDrawer(
          header: const Text('Library'),
          destinations: _places,
          selectedIndex: 0,
          onDestinationSelected: on,
        ),
      ),
    ]) {
      int? chosen;
      await pumpLacquer(tester, build((i) => chosen = i), width: 1024);
      await tester.tap(find.bySemanticsLabel('Settings\nTab 3 of 3'));
      expect(chosen, 2);
    }
  });
}
