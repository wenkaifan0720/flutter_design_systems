// Every part takes a style over its component theme, and every component
// theme copies, merges and blends slot by slot.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Widget _host(Widget child, {Fluent2ComponentThemes? components}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (BuildContext context, Widget? page) => Fluent2Host(
    light: components == null
        ? null
        : Fluent2ThemeData.lapis().copyWith(components: components),
    brightness: Brightness.light,
    child: page!,
  ),
  home: Scaffold(body: Center(child: child)),
);

const _ink = Color(0xFF123456);
const _plate = Color(0xFFABCDEF);

Fluent2Style _fill(Color c) =>
    Fluent2Style(backgroundColor: WidgetStatePropertyAll(c));

Iterable<ShapeDecoration> _plates(WidgetTester t, Finder part) => t
    .widgetList<DecoratedBox>(
      find.descendant(of: part, matching: find.byType(DecoratedBox)),
    )
    .map((b) => b.decoration)
    .whereType<ShapeDecoration>();

void main() {
  test('component themes copy, merge and blend slot by slot', () {
    const none = Fluent2ComponentThemes();
    expect(none.isEmpty, isTrue);
    final rated = none.copyWith(rating: _fill(_plate), kbd: _fill(_ink));
    expect(rated.isEmpty, isFalse);
    expect(rated.rating.backgroundColor?.resolve({}), _plate);
    expect(rated.kbd.backgroundColor?.resolve({}), _ink);
    expect(rated.copyWith(), rated);
    expect(rated.copyWith().hashCode, rated.hashCode);

    final over = none.copyWith(
      rating: const Fluent2Style(foregroundColor: WidgetStatePropertyAll(_ink)),
    );
    final merged = rated.merge(over);
    expect(merged.rating.backgroundColor?.resolve({}), _plate);
    expect(merged.rating.foregroundColor?.resolve({}), _ink);
    expect(merged.kbd, rated.kbd);
    expect(rated.merge(null), rated);

    final half = Fluent2ComponentThemes.lerp(none, rated, 0.5);
    for (final states in [
      <WidgetState>{},
      {WidgetState.hovered},
    ]) {
      expect(
        half.rating.backgroundColor?.resolve(states),
        Fluent2Style.lerp(
          none.rating,
          rated.rating,
          0.5,
        )?.backgroundColor?.resolve(states),
      );
    }
    expect(
      half.kbd.backgroundColor?.resolve({}),
      Fluent2Style.lerp(none.kbd, rated.kbd, 0.5)?.backgroundColor?.resolve({}),
    );
    expect(Fluent2ComponentThemes.lerp(none, rated, 1), rated);
  });

  testWidgets('an untouched part draws no plate of its own', (t) async {
    await t.pumpWidget(_host(const Fluent2Kbd(['Ctrl', 'K'])));
    expect(_plates(t, find.byType(Fluent2Kbd)), isEmpty);
  });

  testWidgets('a part draws its style over its component theme', (t) async {
    await t.pumpWidget(
      _host(
        const Fluent2Kbd(['Ctrl', 'K']),
        components: const Fluent2ComponentThemes().copyWith(kbd: _fill(_plate)),
      ),
    );
    expect(_plates(t, find.byType(Fluent2Kbd)).map((d) => d.color), [_plate]);

    await t.pumpWidget(
      _host(
        Fluent2Kbd(
          const ['Ctrl', 'K'],
          style: Fluent2Style(
            backgroundColor: const WidgetStatePropertyAll(_ink),
            side: const WidgetStatePropertyAll(
              BorderSide(color: _plate, width: 3),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
            padding: const WidgetStatePropertyAll(EdgeInsets.all(5)),
            minimumSize: const WidgetStatePropertyAll(Size(120, 48)),
          ),
        ),
        components: const Fluent2ComponentThemes().copyWith(kbd: _fill(_plate)),
      ),
    );
    final plate = _plates(t, find.byType(Fluent2Kbd)).single;
    expect(plate.color, _ink);
    final shape = plate.shape as RoundedRectangleBorder;
    expect(shape.side, const BorderSide(color: _plate, width: 3));
    expect(shape.borderRadius, BorderRadius.circular(7));
    final size = t.getSize(find.byType(Fluent2Kbd));
    expect(size.width, greaterThanOrEqualTo(120));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('a style sets the words\' default style below a part', (t) async {
    await t.pumpWidget(
      _host(
        const Fluent2Divider(
          label: Text('Today'),
          style: Fluent2Style(
            foregroundColor: WidgetStatePropertyAll(_ink),
            textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 21)),
          ),
        ),
      ),
    );
    final words = DefaultTextStyle.of(t.element(find.text('Today'))).style;
    expect(words.fontSize, 21);
    expect(words.color, _ink);
  });

  testWidgets('every new part theme reaches its part', (t) async {
    final parts = <String, (Widget, Fluent2ComponentThemes)>{
      'divider': (
        const Fluent2Divider(),
        const Fluent2ComponentThemes().copyWith(divider: _fill(_plate)),
      ),
      'spinner': (
        const Fluent2Spinner(),
        const Fluent2ComponentThemes().copyWith(spinner: _fill(_plate)),
      ),
      'skeleton': (
        const Fluent2SkeletonItem(),
        const Fluent2ComponentThemes().copyWith(skeleton: _fill(_plate)),
      ),
    };
    for (final MapEntry(key: name, value: (part, themes)) in parts.entries) {
      await t.pumpWidget(_host(part, components: themes));
      // The host eases from one theme to the next.
      await t.pump(const Duration(seconds: 1));
      expect(
        _plates(t, find.byWidget(part)).map((d) => d.color),
        contains(_plate),
        reason: name,
      );
    }
  });
}
