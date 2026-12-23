import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final direction in TextDirection.values) {
    group('A row and the control on its end, ${direction.name}', () {
      late Set<WidgetState> row, control;
      late List<String> presses;

      Future<void> show(WidgetTester tester) async {
        row = {};
        control = {};
        presses = [];
        Widget part(
          String name,
          Size size,
          void Function(Set<WidgetState> states) states,
        ) => RawButton(
          semanticLabel: name,
          onPressed: () => presses.add(name),
          builder: (_, now, _) {
            states(now);
            return SizedBox.fromSize(size: size);
          },
        );
        await tester.pumpWidget(
          Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: 300,
                  child: StintRow(
                    reach: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 1,
                    ),
                    row: part('Row', const Size(0, 32), (now) => row = now),
                    control: part(
                      'Menu',
                      const Size.square(40),
                      (now) => control = now,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Finder named(String name) => find.byWidgetPredicate(
        (widget) => widget is RawButton && widget.semanticLabel == name,
      );

      testWidgets('The row runs past the list, the control ends on its edge', (
        tester,
      ) async {
        await show(tester);
        expect(
          tester.getRect(named('Row')),
          const Rect.fromLTWH(8, 19, 324, 42),
        );
        expect(
          tester.getRect(named('Menu')),
          Rect.fromLTWH(direction == TextDirection.ltr ? 280 : 20, 20, 40, 40),
        );
      });

      testWidgets('A pointer on the control rests on the row too', (
        tester,
      ) async {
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

      testWidgets('A press on the control is not the row\'s', (tester) async {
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

      testWidgets('A screen reader hears the row, then the control', (
        tester,
      ) async {
        await show(tester);
        expect(
          tester.semantics.simulatedAccessibilityTraversal().map(
            (node) => node.label,
          ),
          ['Row', 'Menu'],
        );
        expect(
          tester
              .getSemantics(named('Row'))
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );
      });
    });
  }

  testWidgets('A pointer on a list\'s grip rests on the row it moves', (
    tester,
  ) async {
    var row = <WidgetState>{};
    double? kept;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: StintGripList(
              builder: (item) => Row(
                children: [
                  Expanded(
                    child: item((beside) {
                      kept = beside;
                      return StintRow(
                        reach: EdgeInsetsDirectional.only(end: beside),
                        row: RawButton(
                          semanticLabel: 'Row',
                          onPressed: () {},
                          builder: (context, states, child) {
                            row = {...states};
                            return const SizedBox(height: 40);
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(
                    key: ValueKey('grip'),
                    width: 24,
                    height: 24,
                    child: ColoredBox(color: Color(0xFF000000)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(kept, 24);
    expect(tester.getRect(find.byType(RawButton)).right, 300);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: tester.getCenter(find.byKey(const ValueKey('grip'))),
    );
    await tester.pump();
    expect(row, contains(WidgetState.hovered));
    await mouse.moveTo(const Offset(200, 200));
    await tester.pump();
    expect(row, isNot(contains(WidgetState.hovered)));
  });
}
