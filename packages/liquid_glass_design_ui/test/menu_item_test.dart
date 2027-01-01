import 'dart:ui' show CheckedState, SemanticsRole;

import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The one kind of row that every menu takes: what a finger's menus make of each part of it. desk_menu_test has a desktop's.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  List<GlassMenuItem> items() => [
    GlassMenuItem(label: 'Copy', onPressed: () => chosen.add('Copy')),
    GlassMenuItem.submenu(
      label: 'Sort By',
      items: [
        GlassMenuItem(label: 'Date', onPressed: () => chosen.add('Date')),
        GlassMenuItem(label: 'Name', onPressed: () => chosen.add('Name')),
      ],
    ),
    const GlassMenuItem.divider(),
    GlassMenuItem(
      label: 'Filters',
      subtitle: '3 on',
      checked: true,
      onPressed: () => chosen.add('Filters'),
    ),
  ];

  Future<void> show(
    WidgetTester t,
    Widget child, {
    Size size = const Size(390, 844),
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: GlassScope(
            child: Padding(
              padding: const EdgeInsets.all(60),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  const square = SizedBox.square(
    key: Key('button'),
    dimension: 48,
    child: ColoredBox(color: Color(0xFF606060)),
  );
  Widget button() =>
      GlassMenu(semanticLabel: 'More', items: items(), child: square);
  Widget held() =>
      GlassContextMenu(semanticLabel: 'More', items: items(), child: square);

  final rows = find.byType(GlassRow);
  Rect row(WidgetTester t, String name) =>
      t.getRect(find.ancestor(of: find.text(name).last, matching: rows).first);

  for (final (name, menu, open) in [
    (
      'a button',
      button,
      (WidgetTester t) => t.tap(find.byKey(const Key('button'))),
    ),
    (
      'a context menu',
      held,
      (WidgetTester t) async {
        final finger = await t.startGesture(
          t.getCenter(find.byKey(const Key('button'))),
        );
        await t.pump(const Duration(milliseconds: 800));
        await finger.up();
      },
    ),
  ]) {
    testWidgets('$name says of a row with a check that it toggles', (t) async {
      final heard = t.ensureSemantics();
      await show(t, menu());
      await open(t);
      await t.pumpAndSettle();
      SemanticsData said(Finder of) => t.getSemantics(of).getSemanticsData();
      // A browser passes on that it is on only with this role.
      final filters = said(find.textContaining('Filters'));
      expect(filters.role, SemanticsRole.menuItemCheckbox);
      expect(filters.flagsCollection.isChecked, CheckedState.isTrue);
      expect(said(find.text('Copy')).role, SemanticsRole.menuItem);
      heard.dispose();
    });

    testWidgets('$name sets groups 21 apart', (t) async {
      await show(t, menu());
      await open(t);
      await t.pumpAndSettle();
      expect(
        row(t, 'Filters').top - row(t, 'Sort By').bottom,
        moreOrLessEquals(21, epsilon: .1),
      );
    });

    testWidgets("$name lays a submenu's rows over its own, under a heading", (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await show(t, menu());
      await open(t);
      await t.pumpAndSettle();
      final from = row(t, 'Sort By');
      await t.tap(find.text('Sort By'));
      await t.pumpAndSettle();
      expect(find.text('Sort By'), findsNWidgets(2));
      final heading = row(t, 'Sort By');
      // Apple's: 3.6 over a row 52 down the menu.
      expect(heading.top, moreOrLessEquals(from.top - 3.6, epsilon: .1));
      expect(heading.left, moreOrLessEquals(from.left, epsilon: 1));
      expect(heading.width, moreOrLessEquals(from.width, epsilon: 1));
      expect(row(t, 'Date').top, greaterThan(heading.bottom + 20));
      expect(
        t.getSemantics(find.text('Date')),
        isSemantics(label: 'Date', hasTapAction: true),
      );

      // Its heading takes it back, and the menu stays.
      await t.tap(find.text('Sort By').last);
      await t.pumpAndSettle();
      expect(find.text('Date'), findsNothing);
      expect(find.text('Copy'), findsOneWidget);

      await t.tap(find.text('Sort By'));
      await t.pumpAndSettle();
      await t.tap(find.text('Name'));
      await t.pumpAndSettle();
      expect(chosen, ['Name']);
      expect(find.text('Copy'), findsNothing);
      semantics.dispose();
    });

    testWidgets('$name lets a submenu grow out of its heading and go back', (
      t,
    ) async {
      await show(t, menu());
      await open(t);
      await t.pumpAndSettle();
      final wide = row(t, 'Copy').width;
      double high() => t
          .getSize(
            find.ancestor(of: find.text('Date'), matching: find.byType(Glass)),
          )
          .height;
      await t.tap(find.text('Sort By'));
      await t.pump();
      // The heading alone, with 10 over and under it.
      expect(high(), moreOrLessEquals(62, epsilon: 1));
      // Of Apple's way to all its rows, 41 % is still to go after 95 ms.
      await t.pump(const Duration(milliseconds: 95));
      final part = high();
      await t.pumpAndSettle();
      final all = high();
      expect((all - part) / (all - 62), moreOrLessEquals(.41, epsilon: .03));
      // The menu under it has drawn back, 4 points on each side.
      expect(row(t, 'Copy').width, moreOrLessEquals(wide * .968, epsilon: .1));

      await t.tap(find.text('Sort By').last);
      await t.pump();
      await t.pump(const Duration(milliseconds: 95));
      expect(high(), moreOrLessEquals(all + 62 - part, epsilon: 6));
      await t.pumpAndSettle();
      expect(find.text('Date'), findsNothing);
      expect(row(t, 'Copy').width, moreOrLessEquals(wide, epsilon: .1));
    });

    testWidgets('$name shows what is on and the second line', (t) async {
      final semantics = t.ensureSemantics();
      await show(t, menu());
      await open(t);
      await t.pumpAndSettle();
      expect(find.text('3 on'), findsOneWidget);
      expect(
        row(t, 'Filters').height - row(t, 'Copy').height,
        moreOrLessEquals(18, epsilon: .1),
      );
      // Every row keeps the check's column.
      expect(
        t.getRect(find.text('Copy')).left,
        t.getRect(find.text('Filters')).left,
      );
      expect(
        t.getSemantics(find.text('Filters')),
        isSemantics(
          label: 'Filters, 3 on',
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      semantics.dispose();
    });
  }

  testWidgets('a tap on the grey menu behind a submenu takes it back', (
    t,
  ) async {
    await show(t, button());
    await t.tap(find.byKey(const Key('button')));
    await t.pumpAndSettle();
    await t.tap(find.text('Sort By'));
    await t.pumpAndSettle();
    await t.tapAt(row(t, 'Copy').center);
    await t.pumpAndSettle();
    expect(find.text('Date'), findsNothing);
    expect(find.text('Copy'), findsOneWidget);
    expect(chosen, isEmpty);
    // Beside them, both go.
    await t.tap(find.text('Sort By'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(30, 800));
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);
    // And the menu opens without it.
    await t.tap(find.byKey(const Key('button')));
    await t.pumpAndSettle();
    expect(find.text('Date'), findsNothing);
  });

  testWidgets('the keys go into a submenu and back out', (t) async {
    await show(t, button());
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    // On the heading first.
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.text('Date'), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(chosen, ['Date']);
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('a submenu near the foot of the screen shows all its rows', (
    t,
  ) async {
    await show(
      t,
      GlassMenu(
        semanticLabel: 'More',
        items: [
          for (var i = 0; i < 9; i++)
            GlassMenuItem(label: 'Row $i', onPressed: () {}),
          GlassMenuItem.submenu(
            label: 'More rows',
            items: [
              for (var i = 0; i < 6; i++)
                GlassMenuItem(label: 'Sub $i', onPressed: () {}),
            ],
          ),
        ],
        child: square,
      ),
      size: const Size(390, 560),
    );
    await t.tap(find.byKey(const Key('button')));
    await t.pumpAndSettle();
    await t.tap(find.text('More rows'));
    await t.pumpAndSettle();
    expect(row(t, 'Sub 5').bottom, lessThanOrEqualTo(560 - 16));
  });
}
