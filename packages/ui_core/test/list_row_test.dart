// RawListRow: a row as wide as its list, with a control of its own on its end.
// The row's states run under the control, a press on the control is the
// control's alone, and the two are two stops, the row first.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final direction in TextDirection.values) {
    group('In ${direction.name}', () {
      late Set<WidgetState> row, control;
      late List<String> presses;

      Finder named(String name) => find.byWidgetPredicate(
        (widget) => widget is RawButton && widget.semanticLabel == name,
      );

      Future<void> show(
        WidgetTester tester, {
        Size size = const Size(56, 40),
        double height = 32,
      }) async {
        row = {};
        control = {};
        presses = [];
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            // As an app in a right-to-left language says it.
            builder: (context, page) => Semantics(
              container: true,
              textDirection: direction,
              child: Directionality(textDirection: direction, child: page!),
            ),
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                child: RawListRow(
                  control: RawButton(
                    semanticLabel: 'Menu',
                    onPressed: () => presses.add('Menu'),
                    builder: (context, states, _) {
                      control = {...states};
                      return SizedBox.fromSize(size: size);
                    },
                  ),
                  builder: (context, room) => RawButton(
                    semanticLabel: 'Row',
                    onPressed: () => presses.add('Row'),
                    builder: (context, states, _) {
                      row = {...states};
                      return SizedBox(
                        height: height,
                        child: Row(
                          children: [
                            const Expanded(
                              child: SizedBox.expand(key: ValueKey('words')),
                            ),
                            room,
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      }

      testWidgets('the row runs under the control, its words clear of it', (
        tester,
      ) async {
        final ltr = direction == TextDirection.ltr;
        await show(tester);
        expect(
          tester.getRect(named('Row')),
          const Rect.fromLTWH(0, 0, 300, 40),
        );
        expect(
          tester.getRect(named('Menu')),
          Rect.fromLTWH(ltr ? 244 : 0, 0, 56, 40),
        );
        final words = tester.getRect(find.byKey(const ValueKey('words')));
        expect((words.left, words.right), ltr ? (0, 244) : (56, 300));

        // A control that changes its size takes other room at once, on the
        // middle of a higher row.
        await show(tester, size: const Size(80, 20), height: 60);
        expect(
          tester.getRect(named('Menu')),
          Rect.fromLTWH(ltr ? 220 : 0, 20, 80, 20),
        );
        final now = tester.getRect(find.byKey(const ValueKey('words')));
        expect((now.left, now.right), ltr ? (0, 220) : (80, 300));
      });

      testWidgets('a pointer on the control is on the row too', (tester) async {
        await show(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(named('Row')));
        await tester.pump();
        expect(row, contains(WidgetState.hovered));
        expect(control, isNot(contains(WidgetState.hovered)));
        await mouse.moveTo(tester.getCenter(named('Menu')));
        await tester.pump();
        expect(row, contains(WidgetState.hovered));
        expect(control, contains(WidgetState.hovered));
        await mouse.moveTo(const Offset(200, 200));
        await tester.pump();
        expect(row, isNot(contains(WidgetState.hovered)));
        expect(control, isNot(contains(WidgetState.hovered)));
      });

      testWidgets('a press on the control does not press the row', (
        tester,
      ) async {
        await show(tester);
        final finger = await tester.startGesture(
          tester.getCenter(named('Menu')),
        );
        await tester.pump(kPressTimeout);
        expect(control, contains(WidgetState.pressed));
        expect(row, isNot(contains(WidgetState.pressed)));
        await finger.up();
        await tester.pumpAndSettle();
        expect(presses, ['Menu']);
        await tester.tap(named('Row'));
        await tester.pumpAndSettle();
        expect(presses, ['Menu', 'Row']);
      });

      testWidgets('Tab and a screen reader reach the row, then the control', (
        tester,
      ) async {
        await show(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(row, contains(WidgetState.focused));
        expect(control, isNot(contains(WidgetState.focused)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(row, isNot(contains(WidgetState.focused)));
        expect(control, contains(WidgetState.focused));

        for (final name in ['Row', 'Menu']) {
          final node = tester.getSemantics(named(name));
          expect(node.label, name);
          expect(
            node.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );
        }
        expect(
          tester.semantics.simulatedAccessibilityTraversal().map(
            (node) => node.label,
          ),
          ['Row', 'Menu'],
        );
      });
    });
  }

  testWidgets('the control stands where the row puts its room', (tester) async {
    Future<Rect> stand(Widget Function(Widget room) row) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: RawListRow(
                control: const SizedBox(
                  key: ValueKey('control'),
                  width: 40,
                  height: 40,
                ),
                builder: (context, room) => row(room),
              ),
            ),
          ),
        ),
      );
      return tester.getRect(find.byKey(const ValueKey('control')));
    }

    const words = Expanded(child: SizedBox(height: 20));
    // In the row's padding, which it doesn't count as its room.
    expect(
      await stand(
        (room) => Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [words, room]),
        ),
      ),
      const Rect.fromLTWH(248, 12, 40, 40),
    );
    expect(tester.getSize(find.byType(RawListRow)).height, 64);
    // Over the padding, its room without a height.
    expect(
      await stand(
        (room) => Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              words,
              SizedBox(height: 0, child: room),
            ],
          ),
        ),
      ),
      const Rect.fromLTWH(248, 2, 40, 40),
    );
    expect(tester.getSize(find.byType(RawListRow)).height, 44);
    // Under the words.
    expect(
      await stand(
        (room) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [const SizedBox(height: 20), room],
        ),
      ),
      const Rect.fromLTWH(0, 20, 40, 40),
    );
  });

  testWidgets('a row in a row has a control of its own at each end', (
    tester,
  ) async {
    Widget control(String name, double width) =>
        SizedBox(key: ValueKey(name), width: width, height: 20);
    Future<List<Rect>> stand(double first, double last) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: RawListRow(
                control: control('first', first),
                builder: (context, start) => RawListRow(
                  control: control('last', last),
                  builder: (context, end) => Row(
                    children: [
                      start,
                      const Expanded(
                        child: SizedBox(key: ValueKey('words'), height: 40),
                      ),
                      end,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return [
        for (final name in ['first', 'words', 'last'])
          tester.getRect(find.byKey(ValueKey(name))),
      ];
    }

    expect(await stand(40, 60), const [
      Rect.fromLTWH(0, 10, 40, 20),
      Rect.fromLTWH(40, 0, 200, 40),
      Rect.fromLTWH(240, 10, 60, 20),
    ]);
    // Each follows its own control's size.
    expect(await stand(80, 30), const [
      Rect.fromLTWH(0, 10, 80, 20),
      Rect.fromLTWH(80, 0, 190, 40),
      Rect.fromLTWH(270, 10, 30, 20),
    ]);
  });

  testWidgets('the control follows its room as the row moves it', (
    tester,
  ) async {
    final before = ValueNotifier<double>(20);
    addTearDown(before.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: RawListRow(
              control: const SizedBox.square(
                key: ValueKey('control'),
                dimension: 40,
              ),
              // Of one size whatever it holds, so what is around it isn't laid
              // out again.
              builder: (context, room) => SizedBox(
                height: 60,
                child: Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: before,
                      builder: (context, width, _) => SizedBox(width: width),
                    ),
                    room,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final control = find.byKey(const ValueKey('control'));
    expect(tester.getTopLeft(control), const Offset(20, 10));
    before.value = 120;
    await tester.pump();
    expect(tester.getTopLeft(control), const Offset(120, 10));
  });

  testWidgets('it measures itself before it is laid out', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            child: IntrinsicHeight(
              child: RawListRow(
                control: const SizedBox(width: 40, height: 44),
                builder: (context, room) => Row(
                  children: [
                    const Expanded(child: SizedBox(height: 20)),
                    room,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RawListRow)), const Size(300, 44));
  });
}
