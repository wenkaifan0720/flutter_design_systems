// On a desktop a strip of tabs longer than its room scrolls with no scrollbar
// over its labels, as Material's TabBar.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _tabs = [
  'Overview',
  'Supplier reconciliation history',
  'Activity',
  'Documents',
  'Closing notes',
];

void main() {
  setUpAll(neumorphicLoadFonts);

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
            NeumorphicApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: Center(
                child: ValueListenableBuilder<int>(
                  valueListenable: selected,
                  builder: (context, index, _) => NeumorphicTabBar(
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
              of: find.byType(NeumorphicTabBar),
              matching: find.byType(RawScrollbar),
            ),
            findsNothing,
            reason: '$width wide at $scale',
          );
          await tester.pumpAndSettle();
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
