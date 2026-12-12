// On a desktop a strip of tabs longer than its room scrolls the chosen one
// into view with no scrollbar over its labels, as Material's TabBar.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _tabs = [
  'Overview',
  'Supplier reconciliation history',
  'Activity',
  'Documents',
  'Closing notes',
];

void main() {
  setUpAll(fluent2LoadFonts);

  for (final direction in TextDirection.values) {
    testWidgets('no scrollbar over the tabs, ${direction.name}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final selected = ValueNotifier(0);
      addTearDown(selected.dispose);
      for (final width in const [390.0, 820.0, 1440.0]) {
        for (final scale in const [1.0, 2.0]) {
          tester.view.physicalSize = Size(width, 844);
          selected.value = 0;
          await tester.pumpWidget(
            Fluent2App(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: Center(
                child: ValueListenableBuilder<int>(
                  valueListenable: selected,
                  builder: (context, index, _) => Fluent2TabList(
                    tabs: [for (final tab in _tabs) Text(tab)],
                    selectedIndex: index,
                    onChanged: (value) => selected.value = value,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          selected.value = 4;
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
          expect(
            find.descendant(
              of: find.byType(Fluent2TabList),
              matching: find.byType(RawScrollbar),
            ),
            findsNothing,
            reason: '$width wide at $scale',
          );
          await tester.pumpAndSettle();
          final strip = tester.getRect(find.byType(Fluent2TabList));
          final chosen = tester.getRect(find.text(_tabs.last).last);
          expect(chosen.left, greaterThanOrEqualTo(strip.left - .5));
          expect(chosen.right, lessThanOrEqualTo(strip.right + .5));
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
