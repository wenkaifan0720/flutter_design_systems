// On a desktop neither a strip of tabs nor a toolbar that scrolls sideways
// takes a scrollbar: half a line high, it would lie over the labels.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

const _tabs = ['overview', 'supplier reconciliation', 'activity', 'notes'];

void main() {
  setUpAll(termLoadFonts);

  for (final direction in TextDirection.values) {
    testWidgets('no scrollbar over the labels, ${direction.name}', (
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
            TermApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: Column(
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: selected,
                    builder: (context, index, _) => TermTabBar(
                      tabs: [for (final tab in _tabs) Text(tab)],
                      selectedIndex: index,
                      onTap: (value) => selected.value = value,
                    ),
                  ),
                  TermToolbar(
                    children: [
                      for (final tab in _tabs)
                        TermButton(onPressed: () {}, label: Text(tab)),
                    ],
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          selected.value = 3;
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
          for (final strip in [TermTabBar, TermToolbar]) {
            expect(
              find.descendant(
                of: find.byType(strip),
                matching: find.byType(RawScrollbar),
              ),
              findsNothing,
              reason: '$strip, $width wide at $scale',
            );
          }
          await tester.pumpAndSettle();
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
