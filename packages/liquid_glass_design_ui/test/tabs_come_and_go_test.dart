import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Of different widths, and short enough for a strip to have them on one page.
const _names = ['Home', 'Art', 'Miles', 'Blue', 'So'];

// Too long for that: a strip has them in pages.
const _long = ['Library', 'Artists', 'Miles Davis', 'Kind of Blue', 'So What'];

enum _Kind { bar, strip, rail, segments }

void main() {
  late List<String> names;
  late int count, chosen;
  late List<int> calls;
  late StateSetter set;

  Widget app(_Kind kind, {TextDirection direction = TextDirection.ltr}) =>
      GlassApp(
        home: Directionality(
          textDirection: direction,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: StatefulBuilder(
              builder: (context, setter) {
                set = setter;
                void choose(int i) => setter(() => calls.add(chosen = i));
                final tabs = [
                  for (final name in names.take(count))
                    GlassTab(
                      label: name,
                      icon: const SizedBox.square(dimension: 20),
                    ),
                ];
                return switch (kind) {
                  _Kind.bar => GlassTabBar(
                    index: chosen,
                    onChanged: choose,
                    tabs: tabs,
                  ),
                  _Kind.strip => GlassTabBar.strip(
                    index: chosen,
                    onChanged: choose,
                    tabs: tabs,
                  ),
                  _Kind.rail => GlassTabBar.rail(
                    index: chosen,
                    onChanged: choose,
                    tabs: tabs,
                  ),
                  _Kind.segments => GlassSegmentedControl<int>(
                    value: chosen,
                    onChanged: choose,
                    children: {
                      for (final (i, name) in names.take(count).indexed)
                        i: Text(name),
                    },
                  ),
                };
              },
            ),
          ),
        ),
      );

  setUp(() {
    // The same page at one pixel a point: nothing here is read from a picture.
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .implicitView!;
    view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 600);
    addTearDown(view.reset);
    names = _names;
    count = 4;
    chosen = 3;
    calls = [];
  });

  Finder name(int i) => find.text(names[i]).hitTestable();
  Offset at(WidgetTester t, int i) => t.getCenter(name(i).first);
  void change(int places, int place) => set(() {
    count = places;
    chosen = place;
  });

  for (final kind in _Kind.values) {
    for (final direction in [
      TextDirection.ltr,
      // The only one whose places are of different widths.
      if (kind == _Kind.strip) TextDirection.rtl,
    ]) {
      group('${kind.name}, ${direction.name}', () {
        Future<void> open(WidgetTester t) =>
            t.pumpWidget(app(kind, direction: direction));

        testWidgets('one more place, chosen at once', (t) async {
          await open(t);
          change(5, 4);
          await t.pumpAndSettle();
          expect(name(4), findsWidgets);
          await t.tapAt(at(t, 1));
          await t.pumpAndSettle();
          expect(calls, [1]);
        });

        testWidgets('places taken away and given back at rest', (t) async {
          await open(t);
          for (final (places, place) in [(2, 1), (5, 4), (2, 0), (4, 3)]) {
            change(places, place);
            await t.pumpAndSettle();
            expect(name(places - 1), findsWidgets);
          }
        });

        testWidgets('as the lens travels', (t) async {
          await open(t);
          for (final wait in [16, 120, 420]) {
            change(4, 3);
            await t.pumpAndSettle();
            calls.clear();
            await t.tapAt(at(t, 1));
            await t.pump();
            await t.pump(Duration(milliseconds: wait));
            change(2, 1);
            await t.pump(const Duration(milliseconds: 30));
            change(5, 4);
            await t.pumpAndSettle();
            expect(calls, [1], reason: 'after $wait ms');
          }
        });

        for (final moves in [false, true]) {
          testWidgets(
            'the held place goes, the finger ${moves ? 'moves' : 'stays'}',
            (t) async {
              await open(t);
              chosen = 0;
              set(() {});
              await t.pumpAndSettle();
              final finger = await t.startGesture(at(t, 3));
              await t.pump(const Duration(milliseconds: 300));
              change(2, 0);
              await t.pump(const Duration(milliseconds: 50));
              if (moves) await finger.moveBy(const Offset(-6, 0));
              await t.pump(const Duration(milliseconds: 50));
              await finger.up();
              await t.pumpAndSettle();
              expect(calls, isEmpty, reason: 'no place that is gone is chosen');
            },
          );
        }

        // Nobody pressed the places that are left.
        for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
          testWidgets(
            'the held place goes, and the ${kind.name} goes over two others',
            (t) async {
              // Held no longer than a click, and longer.
              for (final (wait, onChosen) in [
                (100, false),
                (400, false),
                (400, true),
              ]) {
                chosen = onChosen ? 3 : 0;
                count = 4;
                calls.clear();
                await open(t);
                set(() {});
                await t.pumpAndSettle();
                final press = await t.startGesture(at(t, 3), kind: kind);
                await t.pump(Duration(milliseconds: wait));
                change(3, 0);
                await t.pump(const Duration(milliseconds: 50));
                for (final to in [at(t, 2), at(t, 1)]) {
                  await press.moveTo(to);
                  await t.pump(const Duration(milliseconds: 50));
                }
                // Longer than a click: nothing begins by itself.
                await t.pump(const Duration(milliseconds: 300));
                await press.up();
                await t.pumpAndSettle();
                expect(
                  calls,
                  isEmpty,
                  reason: 'after $wait ms, chosen before: $onChosen',
                );
                // The next press is one again.
                await t.tapAt(at(t, 1), kind: kind);
                await t.pumpAndSettle();
                expect(calls, [1]);
              }
            },
            variant: const TargetPlatformVariant({
              TargetPlatform.iOS,
              TargetPlatform.macOS,
            }),
          );
        }

        testWidgets('the lens is pulled as places go and come', (t) async {
          await open(t);
          final from = at(t, 3), way = (at(t, 0) - from) / 10;
          final finger = await t.startGesture(from);
          for (var i = 0; i < 10; i++) {
            await finger.moveBy(way);
            await t.pump(const Duration(milliseconds: 16));
            if (i == 4) change(2, 1);
            if (i == 7) change(5, 1);
          }
          await finger.up();
          await t.pumpAndSettle();
          expect(calls.where((i) => i >= count), isEmpty);
        });

        testWidgets('the place with the keyboard goes', (t) async {
          await open(t);
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pumpAndSettle();
          change(2, 1);
          await t.pumpAndSettle();
          change(4, 1);
          await t.pumpAndSettle();
        });
      });
    }
  }

  testWidgets(
    'a strip in pages turns to the chosen place as others come and go',
    (t) async {
      names = _long;
      await t.pumpWidget(app(_Kind.strip));
      await t.pumpAndSettle();
      expect(name(3), findsWidgets);
      expect(name(0), findsNothing);
      for (final wait in [null, 16, 120]) {
        for (final (places, place) in [
          (2, 1),
          (5, 4),
          (3, 0),
          (4, 3),
          (5, 0),
        ]) {
          change(places, place);
          wait == null
              ? await t.pumpAndSettle()
              : await t.pump(Duration(milliseconds: wait));
          if (wait == null) {
            expect(name(place), findsWidgets, reason: '$place of $places');
          }
        }
      }
      await t.pumpAndSettle();
      expect(name(0), findsWidgets);
      await t.tapAt(at(t, 1));
      await t.pumpAndSettle();
      expect(calls, [1]);
    },
  );

  testWidgets('a place that stays is still chosen as others go', (t) async {
    await t.pumpWidget(app(_Kind.strip));
    final finger = await t.startGesture(at(t, 0));
    await t.pump(const Duration(milliseconds: 100));
    change(2, 1);
    await t.pump(const Duration(milliseconds: 100));
    await finger.up();
    await t.pumpAndSettle();
    expect(calls, [0]);
  });
}
