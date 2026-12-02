// The docs round's findings in sketch_ui 0.1.0, one test to each: a list row
// at the side column's foot, a key's tooltip over the menu it opened, the
// command palette's highlighted and hovered rows, and a chip wider than its
// line (the tick an app draws of its own: tick_export_test.dart).
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_parts.dart' show SketchMenuRow;
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

const _places = [
  SketchDestination(icon: SketchIcon(LucideIcons.bookOpen), label: 'Books'),
  SketchDestination(icon: SketchIcon(LucideIcons.settings), label: 'Settings'),
];

Widget _column({required double textScale}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: Row(
      children: [
        SketchSideNavigation(
          destinations: _places,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          header: const Text('Shelf'),
          footer: SketchListTile(
            title: const Text('Mira Okafor'),
            subtitle: const Text('Signed in'),
            onTap: () {},
          ),
        ),
        const Expanded(child: SizedBox.expand()),
      ],
    ),
  ),
);

Future<void> _pumpBare(
  WidgetTester tester,
  Widget child, {
  required Size size,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      debugShowCheckedModeBanner: false,
      builder: (context, _) => SketchHost(
        brightness: Brightness.light,
        child: Directionality(textDirection: TextDirection.ltr, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [1024.0, 1440.0]) {
    testWidgets('a list row stands at the side column\'s foot at $width', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpBare(tester, _column(textScale: 1), size: Size(width, 800));
      expect(tester.takeException(), isNull);
      final row = tester.getRect(find.text('Mira Okafor'));
      expect(row.top, greaterThan(600), reason: 'the row stands at the foot');
      expect(find.bySemanticsLabel(RegExp('Mira Okafor')), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('a short column with twice the text scrolls to its foot row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpBare(tester, _column(textScale: 2), size: const Size(1024, 320));
    expect(tester.takeException(), isNull);
    // The column scrolls to its foot, the row whole there.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Mira Okafor').hitTestable(), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a key\'s tooltip never stands over the menu it opened', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: SketchMenu(
          items: [
            SketchMenuItem(label: 'Rename', onPressed: () {}),
            SketchMenuItem(
              label: 'Delete',
              onPressed: () {},
              isDestructiveAction: true,
            ),
          ],
          builder: (context, toggle, open) => SketchTooltip(
            message: 'More actions',
            child: SketchIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              semanticLabel: 'More',
              onPressed: toggle,
            ),
          ),
        ),
      ),
    );
    final key = tester.getCenter(find.byType(SketchIconButton));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(key);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('More actions'), findsOneWidget, reason: 'resting tip');
    await mouse.down(key);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget, reason: 'the menu is open');
    // The pointer rests on the key, or leaves it and comes back.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('More actions'), findsNothing);
    await mouse.moveTo(key + const Offset(0, 200));
    await tester.pumpAndSettle();
    await mouse.moveTo(key);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('More actions'), findsNothing);
  });

  testWidgets('the palette\'s highlighted row and its hovered row differ', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      SizedBox(
        height: 420,
        child: SketchCommandPalette(
          autofocus: true,
          commands: [
            SketchCommand(label: 'New book', onPressed: () {}),
            SketchCommand(label: 'Open shelf', onPressed: () {}),
            SketchCommand(label: 'Settings', onPressed: () {}),
          ],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    // The pointer rests on Settings (the highlight follows it there); then
    // the keys move the highlight up while the pointer stays.
    await mouse.moveTo(tester.getCenter(find.text('Settings')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    SketchMenuRow row(String label) => tester.widget<SketchMenuRow>(
      find.ancestor(of: find.text(label), matching: find.byType(SketchMenuRow)),
    );
    Color? wash(String label) =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .ancestor(
                            of: find.text(label),
                            matching: find.byType(DecoratedBox),
                          )
                          .last,
                    )
                    .decoration
                as BoxDecoration)
            .color;
    // The row Enter runs carries the zigzag; the row under the pointer a
    // lighter wash of its own.
    expect(row('Open shelf').focused, isTrue);
    expect(row('Settings').focused, isFalse);
    expect(wash('Settings'), isNotNull);
    expect(wash('Open shelf'), isNotNull);
    expect(wash('Open shelf'), isNot(wash('Settings')));
    expect(wash('New book'), isNull);
  });

  testWidgets('a chip wider than its line keeps to it, its name whole', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpSketch(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: SizedBox(
            width: 220,
            child: Wrap(
              children: [
                SketchChip(
                  label: const Text('تبديل المهمة الحالية'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(SketchChip)).width,
      lessThanOrEqualTo(220),
    );
    expect(find.bySemanticsLabel('تبديل المهمة الحالية'), findsOneWidget);
    semantics.dispose();
  });
}
