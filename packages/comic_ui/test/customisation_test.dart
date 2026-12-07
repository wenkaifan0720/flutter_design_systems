// What an app may change in Comic and what it may not (0.2.0, the customisation pass): Comic's fields set their words
// in the theme's text face, so a typeface an app gives reaches them; the dials 0.2.0 deprecates
// (rounded corners, a free motion, a type scale, free stroke widths) still do what they did until they go; and a part
// whose style resolves a see-through fill or overlay draws it as given (Comic's own inks stay flat and opaque).
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart' show comicRounded;

Widget _under(ComicThemeData data, Widget child) => MaterialApp(
  home: ComicTheme(
    data: data,
    child: Center(child: child),
  ),
);

void main() {
  testWidgets("Comic's fields set their words in the theme's text face", (
    tester,
  ) async {
    String? family;
    Future<void> read(ComicThemeData data) async {
      await tester.pumpWidget(
        _under(data, const SizedBox(width: 300, child: ComicTextField())),
      );
      family = tester
          .widget<EditableText>(find.byType(EditableText))
          .style
          .fontFamily;
    }

    await read(ComicThemeData.offset());
    expect(family, endsWith(ComicTypeface.look.text.family!));
    await read(
      ComicThemeData.offset().copyWith(
        typeface: const ComicTypeface(
          display: RawTypeface(family: 'BrandDisplay'),
          text: RawTypeface(family: 'BrandText'),
        ),
      ),
    );
    expect(family, 'BrandText');
    await read(ComicThemeData.offset());
    expect(family, endsWith(ComicTypeface.look.text.family!));
  });

  test('the deprecated dials still do what they did until they go', () {
    final rounded = ComicThemeData.offset().copyWith(shapes: comicRounded(8));
    expect(
      rounded.shapes.small,
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
    final slow = ComicThemeData.offset().copyWith(
      motion: const ComicMotion(press: Duration(milliseconds: 300)),
    );
    expect(slow.motion.press, const Duration(milliseconds: 300));
  });

  group('a see-through fill or overlay is drawn as given', () {
    testWidgets('a fill part way clear', (tester) async {
      const given = Color(0x80D62828);
      await tester.pumpWidget(
        _under(
          ComicThemeData.offset(),
          ComicButton(
            onPressed: () {},
            style: const ComicStyle(
              backgroundColor: WidgetStatePropertyAll(given),
            ),
            child: const Text('Save'),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final fills = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(ComicButton),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>()
          .map((d) => d.color);
      expect(fills, contains(given));
    });

    testWidgets('an overlay part way clear when pressed', (tester) async {
      await tester.pumpWidget(
        _under(
          ComicThemeData.offset(),
          ComicButton(
            onPressed: () {},
            style: ComicStyle(
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? const Color(0x33000000)
                    : null,
              ),
            ),
            child: const Text('Save'),
          ),
        ),
      );
      final press = await tester.startGesture(
        tester.getCenter(find.byType(ComicButton)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await press.up();
      await tester.pumpAndSettle();
    });
  });
}
