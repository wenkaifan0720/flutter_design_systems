import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/chosen_plate.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

// The chosen chip stands on Frosted's chosen plate, as the chosen tab and
// segment do: brighter glass raised off its neighbours, by day and by night,
// so it reads apart at a glance and not by its check alone. Its unchosen
// neighbours are empty openings, a step deeper by day, as a segmented
// track's: on plain glass the white plate stood apart by its check alone.
FrostedGlass _face(WidgetTester t, Key key) => t.widget<FrostedGlass>(
  find
      .descendant(of: find.byKey(key), matching: find.byType(FrostedGlass))
      .first,
);

void main() {
  for (final b in Brightness.values) {
    testWidgets('the chosen chip stands on the chosen plate (${b.name})', (
      t,
    ) async {
      t.view.physicalSize = const Size(390, 200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final theme = FrostedThemeData.opal(b);
      const chosen = Key('chosen'), rest = Key('rest');
      await t.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: FrostedScaffold(
            body: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FrostedChip(
                    const Text('Jazz'),
                    key: rest,
                    selected: false,
                    onPressed: () {},
                  ),
                  FrostedChip(
                    const Text('Folk'),
                    key: chosen,
                    selected: true,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final on = _face(t, chosen), off = _face(t, rest);
      expect(on.color, FrostedChosenPlate.fillOf(theme));
      expect(on.sheen, FrostedChosenPlate.lightOf(theme));
      expect(on.shadows, FrostedChosenPlate.shadowsOf(theme));
      expect(off.color, frostedOpening(theme));
      expect(off.shadows, isEmpty);
    });
  }

  testWidgets("an app's chip fill still wins over the plate", (t) async {
    const chosen = Key('chosen');
    const fill = Color(0xFFE0457B);
    await t.pumpWidget(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        theme: FrostedThemeData.opal(),
        home: FrostedScaffold(
          body: Center(
            child: FrostedChip(
              const Text('Folk'),
              key: chosen,
              selected: true,
              onPressed: () {},
              style: const FrostedStyle(
                backgroundColor: WidgetStatePropertyAll(fill),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(_face(t, chosen).color, fill);
  });
}
