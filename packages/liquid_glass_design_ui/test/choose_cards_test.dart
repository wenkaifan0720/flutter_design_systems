import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A page goes back under a finger from anywhere on it. Over cards that are being chosen it stays, but for its edge.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'while cards are chosen the page goes back from its edge alone, '
      '${direction.name}',
      (t) async {
        t.view
          ..physicalSize = const Size(402, 874)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        var chosen = <int>{};
        final navigator = GlobalKey<NavigatorState>();
        await t.pumpWidget(
          GlassApp(
            navigatorKey: navigator,
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: const Text('First'),
          ),
        );
        Future<void> open({required bool editing}) async {
          navigator.currentState!
              .push(
                GlassPageRoute<void>(
                  builder: (context) => StatefulBuilder(
                    builder: (context, set) {
                      return RawListSelection<int>(
                        values: [for (var i = 0; i < 60; i++) i],
                        selected: chosen,
                        multiple: true,
                        grid: true,
                        editing: editing,
                        onChanged: (now) => set(() => chosen = now),
                        child: GridView.count(
                          crossAxisCount: 3,
                          children: [
                            for (var i = 0; i < 60; i++)
                              RawListSelectionItem<int>(
                                value: i,
                                builder: (context, card) => GestureDetector(
                                  onTap: card.press,
                                  child: ColoredBox(
                                    color: const Color(0xFF808080),
                                    child: Text('$i'),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              )
              .ignore();
          await t.pumpAndSettle();
        }

        // Along the third row, from the page's leading edge.
        Future<void> aside(double from, double to) async {
          Offset at(double x) =>
              Offset(direction == TextDirection.ltr ? x : 402 - x, 330);
          final finger = await t.startGesture(at(from));
          for (var i = 1; i <= 30; i++) {
            await finger.moveTo(Offset.lerp(at(from), at(to), i / 30)!);
            await t.pump(const Duration(milliseconds: 8));
          }
          await finger.up();
          await t.pumpAndSettle();
        }

        await open(editing: false);
        await aside(40, 380);
        expect(chosen, isEmpty);
        expect(find.text('First'), findsOneWidget, reason: 'from anywhere');
        await open(editing: true);
        await aside(40, 380);
        expect(chosen, {6, 7, 8});
        expect(find.text('First'), findsNothing);
        await aside(8, 380);
        expect(chosen, {6, 7, 8});
        expect(find.text('First'), findsOneWidget);
        expect(find.text('7'), findsNothing);
      },
    );
  }
}
