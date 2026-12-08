// On the desktop flavour an icon button is a square at its height, its
// glyph inside it: WinUI's content width never takes it to nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  for (final flavor in Fluent2Flavor.values) {
    testWidgets(
      'an icon button on ${flavor.name} is square, its glyph inside',
      (t) async {
        await t.pumpWidget(
          Fluent2App(
            brightness: Brightness.light,
            light: Fluent2ThemeData.lapis().copyWith(flavor: flavor),
            home: Center(
              child: Fluent2IconButton(
                const Fluent2Icon(Fluent2Icons.alert),
                semanticLabel: 'Alerts',
                onPressed: () {},
              ),
            ),
          ),
        );
        final button = t.getRect(find.byType(Fluent2IconButton));
        final glyph = t.getRect(find.byType(Icon));
        expect(glyph.width, greaterThan(0));
        expect(glyph.width, glyph.height);
        expect(button.width, greaterThanOrEqualTo(button.height));
        expect(button.contains(glyph.center), isTrue);
      },
    );
  }
}
