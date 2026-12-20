import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

// By night an on switch reads as on: its knob lit whole at the track's end
// over a tint strong enough to show. Its knob at the glass's milk over a
// fifth of the tint, it read as a switch turned off and greyed out.
Color _knob(WidgetTester t, Key key) => t
    .widget<FrostedGlass>(
      find
          .descendant(of: find.byKey(key), matching: find.byType(FrostedGlass))
          .last,
    )
    .color!;

void main() {
  for (final b in Brightness.values) {
    testWidgets('an on knob by ${b.name}', (t) async {
      const on = Key('on'), off = Key('off');
      await t.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: FrostedThemeData.opal(b),
          home: FrostedScaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FrostedSwitch(
                    key: on,
                    value: true,
                    semanticLabel: 'On',
                    onChanged: (_) {},
                  ),
                  FrostedSwitch(
                    key: off,
                    value: false,
                    semanticLabel: 'Off',
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final lit = _knob(t, on).a, rest = _knob(t, off).a;
      if (b == Brightness.dark) {
        expect(lit, greaterThan(rest));
        final wash = t
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byKey(on),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((d) => d.decoration)
            .whereType<ShapeDecoration>()
            .map((d) => d.color)
            .nonNulls
            .single;
        expect(wash.a, greaterThanOrEqualTo(.4 - 1e-3));
      } else {
        expect(lit, rest);
      }
    });
  }
}
