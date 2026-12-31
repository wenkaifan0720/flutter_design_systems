// The sheets and the places on their own: a bottom sheet stands on a
// phone's bottom bar and is the dialog on a desk; the side sheet; the
// action sheet; the bar, rail and side column of places. Buttons are found
// by what a screen reader hears, not by their painted capitals.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

const _places = [
  CarbonDestination(icon: CarbonIcon(CarbonIcons.book), label: 'Books'),
  CarbonDestination(icon: CarbonIcon(CarbonIcons.catalog), label: 'Shelves'),
  CarbonDestination(icon: CarbonIcon(CarbonIcons.settings), label: 'Settings'),
];

Future<void> _shell(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CarbonApp(
      home: CarbonScaffold(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: Builder(
          builder: (context) => Center(
            child: CarbonButton(
              onPressed: () => showCarbonBottomSheet<void>(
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
    expect(find.byType(CarbonSheet), findsOneWidget);
    expect(find.byType(CarbonDialog), findsNothing);
    // It ends with the screen, and the places are under it.
    final sheet = tester.getRect(find.byType(CarbonSheet));
    final place = tester.getRect(find.text('Shelves').last);
    expect(sheet.bottom, 844);
    expect(sheet.top, lessThan(place.top));
  });

  testWidgets("with no bar a bottom sheet stands on the screen's foot", (
    tester,
  ) async {
    await pumpCarbon(
      tester,
      Builder(
        builder: (context) => CarbonButton(
          onPressed: () => showCarbonBottomSheet<void>(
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
    expect(tester.getRect(find.byType(CarbonSheet)).bottom, 844);
  });

  testWidgets('a bottom sheet stands in the middle of a desk', (tester) async {
    await _shell(tester, 1440);
    await tester.tap(find.bySemanticsLabel('Move'));
    await tester.pumpAndSettle();
    final window = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(
      tester.getCenter(find.byType(CarbonSheet)),
      offsetMoreOrLessEquals(window.center(Offset.zero), epsilon: 2),
    );
    expect(find.text('Poetry'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close').first);
    await tester.pumpAndSettle();
    expect(find.byType(CarbonSheet), findsNothing);
  });

  testWidgets('a side sheet slides in at the end and closes', (tester) async {
    await pumpCarbon(
      tester,
      Builder(
        builder: (context) => CarbonButton(
          onPressed: () => showCarbonSideSheet<void>(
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
    await pumpCarbon(
      tester,
      Builder(
        builder: (context) => CarbonButton(
          onPressed: () async => chosen = await showCarbonActionSheet<String>(
            context: context,
            title: const Text('Orlando'),
            actions: const [
              CarbonSheetAction(label: 'Move to shelf', value: 'move'),
              CarbonSheetAction(
                label: 'Remove',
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
    await pumpCarbon(
      tester,
      Builder(
        builder: (context) => CarbonButton(
          onPressed: () async {
            chosen = await showCarbonActionSheet<String>(
              context: context,
              actions: const [CarbonSheetAction(label: 'Move', value: 'move')],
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
      (on) => CarbonNavigationBar(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: on,
      ),
      (on) => SizedBox(
        height: 400,
        child: CarbonNavigationRail(
          destinations: _places,
          selectedIndex: 0,
          onDestinationSelected: on,
        ),
      ),
      (on) => SizedBox(
        height: 400,
        child: CarbonSideNavigation(
          header: const Text('Library'),
          destinations: _places,
          selectedIndex: 0,
          onDestinationSelected: on,
        ),
      ),
    ]) {
      int? chosen;
      await pumpCarbon(tester, build((i) => chosen = i), width: 1024);
      await tester.tap(find.bySemanticsLabel('Settings\nTab 3 of 3'));
      expect(chosen, 2);
    }
  });
}
