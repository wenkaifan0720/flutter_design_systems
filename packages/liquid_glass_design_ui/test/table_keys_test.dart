import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A table's arrows, as a Mac's: up and down choose the row before or after, the keyboard goes with the choice and the rows scroll to it.
void main() {
  testWidgets(
    'up and down choose the row before or after and take the keyboard there',
    (t) async {
      t.view
        ..physicalSize = const Size(1000, 500)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      int? chosen;
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: StatefulBuilder(
            builder: (context, setState) => GlassScope(
              child: GlassTable(
                columns: const [
                  GlassTableColumn(label: Text('Place')),
                  GlassTableColumn(label: Text('Nights')),
                ],
                rows: [
                  for (var i = 0; i < 30; i++)
                    GlassTableRow(
                      cells: [Text('Place $i'), Text('$i')],
                      selected: chosen == i,
                      onSelectChanged: (on) =>
                          setState(() => chosen = on ? i : null),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      String? focused() {
        final at = FocusManager.instance.primaryFocus?.context;
        if (at == null) return null;
        for (var i = 0; i < 30; i++) {
          final row = find.ancestor(
            of: find.text('Place $i'),
            matching: find.byWidget(at.widget),
          );
          if (row.evaluate().isNotEmpty) return 'Place $i';
        }
        return null;
      }

      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(focused(), 'Place 0');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(chosen, 0);
      for (final (key, row) in [
        (LogicalKeyboardKey.arrowDown, 1),
        (LogicalKeyboardKey.arrowDown, 2),
        (LogicalKeyboardKey.arrowUp, 1),
      ]) {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        expect(chosen, row, reason: 'chosen after ${key.keyLabel}');
        expect(focused(), 'Place $row', reason: 'the keyboard went with it');
      }
      // Far down, the rows scroll to keep the chosen one in view.
      for (var i = 0; i < 20; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pumpAndSettle();
      }
      expect(chosen, 21);
      final row = t.getRect(find.text('Place 21'));
      expect(row.bottom, lessThanOrEqualTo(500), reason: 'scrolled into view');
      // At the top, up goes nowhere.
      for (var i = 0; i < 25; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pumpAndSettle();
      }
      expect(chosen, 0);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  group('by their keys', () {
    const places = ['Oslo', 'Lima', 'Lisbon', 'Porto', 'Quito', 'Rome'];
    late Set<LocalKey> chosen;
    late List<String> opened;
    setUp(() {
      chosen = {const ValueKey('Lisbon')};
      opened = [];
    });

    Future<void> show(
      WidgetTester t, {
      bool multiple = false,
      bool chooses = true,
    }) async {
      t.view
        ..physicalSize = const Size(1000, 500)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        GlassApp(
          home: StatefulBuilder(
            builder: (context, set) => Column(
              children: [
                Expanded(
                  child: GlassTable(
                    columns: const [
                      GlassTableColumn(label: Text('Place')),
                      GlassTableColumn(label: Text('Nights')),
                    ],
                    selected: chooses ? chosen : null,
                    onSelectionChanged: chooses
                        ? (now) => set(() => chosen = now)
                        : null,
                    multipleSelection: multiple,
                    rows: [
                      for (final place in places)
                        GlassTableRow(
                          key: ValueKey(place),
                          cells: [Text(place), const Text('2')],
                          onActivate: () => opened.add(place),
                        ),
                    ],
                  ),
                ),
                GlassButton(
                  onPressed: () => opened.add('button'),
                  child: const Text('Book'),
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    List<String> now() => [
      for (final place in places)
        if (chosen.contains(ValueKey(place))) place,
    ];
    Future<void> held(
      WidgetTester t,
      LogicalKeyboardKey? key,
      Future<void> Function() act,
    ) async {
      if (key != null) await t.sendKeyDownEvent(key);
      await act();
      if (key != null) await t.sendKeyUpEvent(key);
      await t.pump(kDoubleTapTimeout);
      await t.pumpAndSettle();
    }

    Future<void> key(
      WidgetTester t,
      LogicalKeyboardKey key, [
      LogicalKeyboardKey? with_,
    ]) => held(t, with_, () => t.sendKeyEvent(key));
    Future<void> click(
      WidgetTester t,
      String place, [
      LogicalKeyboardKey? with_,
    ]) => held(
      t,
      with_,
      () => t.tap(find.text(place), kind: PointerDeviceKind.mouse),
    );

    const down = LogicalKeyboardKey.arrowDown,
        up = LogicalKeyboardKey.arrowUp,
        shift = LogicalKeyboardKey.shiftLeft,
        command = LogicalKeyboardKey.metaLeft;
    final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

    testWidgets(
      'the arrows go on from the chosen row; Tab comes to the rows once',
      (t) async {
        await show(t);
        await key(t, LogicalKeyboardKey.tab);
        await key(t, down);
        expect(now(), ['Porto']);
        await key(t, up, LogicalKeyboardKey.altLeft);
        expect(now(), ['Oslo']);
        await key(t, up);
        expect(now(), ['Oslo']);
        await key(t, LogicalKeyboardKey.keyQ);
        expect(now(), ['Quito']);
        await key(t, LogicalKeyboardKey.enter);
        expect(opened, ['Quito']);
        await key(t, LogicalKeyboardKey.tab);
        await key(t, down);
        expect(now(), ['Quito'], reason: 'Tab has left the rows');
      },
      variant: mac,
    );

    testWidgets(
      'several: Shift chooses up to a row and back, Command one more or less, Command-A all',
      (t) async {
        await show(t, multiple: true);
        await click(t, 'Lima');
        expect(now(), ['Lima']);
        await click(t, 'Porto', shift);
        expect(now(), ['Lima', 'Lisbon', 'Porto']);
        await key(t, up, shift);
        expect(now(), ['Lima', 'Lisbon']);
        await click(t, 'Rome', command);
        expect(now(), ['Lima', 'Lisbon', 'Rome']);
        await click(t, 'Lisbon', command);
        expect(now(), ['Lima', 'Rome']);
        await key(t, LogicalKeyboardKey.keyA, command);
        expect(now(), places);
        await click(t, 'Quito');
        expect(now(), ['Quito'], reason: 'a plain click leaves only that one');
        expect(opened, isEmpty);
      },
      variant: mac,
    );

    testWidgets('a double click opens a row', (t) async {
      await show(t);
      for (var i = 0; i < 2; i++) {
        await t.tap(find.text('Rome'), kind: PointerDeviceKind.mouse);
        await t.pump(const Duration(milliseconds: 80));
      }
      expect(now(), ['Rome']);
      expect(opened, ['Rome']);
      await t.pumpAndSettle();
    }, variant: mac);

    testWidgets(
      'with onActivate alone a click opens a row, and the arrows only move the keyboard',
      (t) async {
        await show(t, chooses: false);
        await click(t, 'Lima');
        expect(opened, ['Lima']);
        await key(t, LogicalKeyboardKey.tab);
        await key(t, down);
        await key(t, down);
        expect(opened, ['Lima']);
        await key(t, LogicalKeyboardKey.enter);
        expect(opened, ['Lima', 'Lisbon']);
      },
      variant: mac,
    );
  });
}
