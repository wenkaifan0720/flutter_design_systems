// On a desktop a strip longer than its room scrolls sideways with no
// scrollbar over its foot, as a strip of tabs does.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _words = [
  'Overview',
  'Supplier reconciliation',
  'Activity',
  'Documents',
  'Closing notes',
];

final _strips = <String, Widget>{
  'MinimalMenuBar': MinimalMenuBar(
    menus: [
      for (final word in _words)
        MinimalMenuEntry(
          word,
          children: [MinimalMenuEntry('Open', onPressed: () {})],
        ),
    ],
  ),
  'MinimalToolbar': MinimalToolbar(
    semanticLabel: 'Order',
    children: [
      for (final word in _words)
        MinimalButton(onPressed: () {}, child: Text(word)),
    ],
  ),
  'MinimalFilterBar': MinimalFilterBar(
    children: [
      for (final word in _words)
        MinimalButton(onPressed: () {}, child: Text(word)),
    ],
  ),
};

void main() {
  setUpAll(minimalLoadFonts);

  for (final MapEntry(key: name, value: strip) in _strips.entries) {
    for (final direction in TextDirection.values) {
      testWidgets('$name draws no scrollbar, ${direction.name}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var scrolled = false;
        for (final width in const [390.0, 820.0, 1440.0]) {
          for (final scale in const [1.0, 2.0]) {
            tester.view.physicalSize = Size(width, 844);
            await tester.pumpWidget(
              MinimalApp(
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: Directionality(
                    textDirection: direction,
                    child: child!,
                  ),
                ),
                home: Center(child: strip),
              ),
            );
            await tester.pumpAndSettle();
            final part = find.byWidget(strip);
            for (final state in tester.stateList<ScrollableState>(
              find.descendant(of: part, matching: find.byType(Scrollable)),
            )) {
              scrolled |= state.position.maxScrollExtent > 0;
              state.position.jumpTo(state.position.maxScrollExtent);
            }
            await tester.pump(const Duration(milliseconds: 200));
            expect(tester.takeException(), isNull);
            expect(
              find.descendant(of: part, matching: find.byType(RawScrollbar)),
              findsNothing,
              reason: '$width wide at $scale',
            );
            await tester.pumpAndSettle();
          }
        }
        expect(scrolled, isTrue, reason: 'the strip outruns its room');
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
