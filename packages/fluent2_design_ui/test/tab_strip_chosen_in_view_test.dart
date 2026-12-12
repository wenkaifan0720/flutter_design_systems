// A strip of tabs longer than its room keeps the chosen tab in view: as it
// opens, as the choice moves along it, whoever moves it, and as its room
// changes.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _tabs = {
  TextDirection.ltr: [
    'Overview',
    'Supplier reconciliation',
    'Activity',
    'Documents',
    'Closing notes',
  ],
  TextDirection.rtl: [
    'نظرة عامة',
    'تسوية حسابات الموردين',
    'النشاط',
    'المستندات',
    'ملاحظات ختامية',
  ],
};

Finder _words(String name) => find.byWidgetPredicate(
  (w) =>
      w is RichText && w.text.toPlainText().toLowerCase() == name.toLowerCase(),
);

// [name] lies in the part of its strip the window shows; one wider than that
// shows where it starts.
void _expectInView(WidgetTester tester, String name, TextDirection direction) {
  final words = tester.getRect(_words(name).last);
  final strip = find.ancestor(
    of: _words(name).last,
    matching: find.byType(Scrollable),
  );
  var room = Offset.zero & tester.view.physicalSize;
  if (strip.evaluate().isNotEmpty) {
    room = room.intersect(tester.getRect(strip.first));
  }
  final whole = words.width <= room.width - 32;
  final rtl = direction == TextDirection.rtl;
  final left = words.left >= room.left - .5;
  final right = words.right <= room.right + .5;
  expect(
    whole ? left && right : (rtl ? right : left),
    isTrue,
    reason: '$name at $words in $room',
  );
}

void main() {
  setUpAll(fluent2LoadFonts);

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('the chosen tab stands in view, $width wide at $scale, '
            '${direction.name}', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 844);
          addTearDown(tester.view.reset);
          final selected = ValueNotifier(4);
          addTearDown(selected.dispose);
          final tabs = _tabs[direction]!;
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
                    tabs: [for (final tab in tabs) Text(tab)],
                    selectedIndex: index,
                    onChanged: (value) => selected.value = value,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // As it opens, then along the strip and back.
          for (final index in const [4, 1, 3, 0, 2, 4, 0, 4]) {
            selected.value = index;
            await tester.pumpAndSettle();
            _expectInView(tester, tabs[index], direction);
          }
          // In a narrower window, then a wider one.
          for (final room in [width * .7, width]) {
            tester.view.physicalSize = Size(room, 844);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            _expectInView(tester, tabs[4], direction);
          }
        });
      }
    }
  }

  testWidgets('choosing a tab scrolls its row alone, not the page', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final page = ScrollController(initialScrollOffset: 100);
    final selected = ValueNotifier(0);
    addTearDown(page.dispose);
    addTearDown(selected.dispose);
    final tabs = _tabs[TextDirection.ltr]!;
    await tester.pumpWidget(
      Fluent2App(
        home: SingleChildScrollView(
          controller: page,
          child: Column(
            children: [
              const SizedBox(height: 700),
              ValueListenableBuilder<int>(
                valueListenable: selected,
                builder: (context, index, _) => Fluent2TabList(
                  tabs: [for (final tab in tabs) Text(tab)],
                  selectedIndex: index,
                  onChanged: (value) => selected.value = value,
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(page.offset, 100);
    selected.value = 4;
    await tester.pumpAndSettle();
    expect(page.offset, 100);
    _expectInView(tester, tabs[4], TextDirection.ltr);
  });
}
