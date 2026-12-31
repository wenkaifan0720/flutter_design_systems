// A selected row on a card.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

final _shot = GlobalKey();

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('can be told from the others in ${brightness.name} mode', (
      t,
    ) async {
      await t.pumpWidget(
        RepaintBoundary(
          key: _shot,
          child: FrostedApp(
            brightness: brightness,
            debugShowCheckedModeBanner: false,
            home: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: SizedBox(
                  width: 320,
                  child: FrostedListSection(
                    rows: [
                      for (final name in ['Email', 'Post'])
                        FrostedListTile(
                          title: Text(name),
                          selected: name == 'Email',
                          onPressed: () {},
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final [chosen, other] = await _pixels(t, [
        for (final row in find.byType(FrostedListTile).evaluate())
          () {
            final box = row.renderObject! as RenderBox;
            return box.localToGlobal(box.size.center(Offset.zero));
          }(),
      ]);
      expect(
        (chosen.computeLuminance() + 0.05) / (other.computeLuminance() + 0.05),
        brightness == Brightness.light ? lessThan(0.9) : greaterThan(1.05),
      );
    });
  }
}

// The colours of the pixels drawn at [points].
Future<List<Color>> _pixels(WidgetTester t, List<Offset> points) async {
  final box = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final data = (await t.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData();
    final width = image.width;
    image.dispose();
    return (bytes!, width);
  }))!;
  return [
    for (final p in points)
      () {
        final at = (p.dy.floor() * data.$2 + p.dx.floor()) * 4;
        final b = data.$1;
        return Color.fromARGB(
          b.getUint8(at + 3),
          b.getUint8(at),
          b.getUint8(at + 1),
          b.getUint8(at + 2),
        );
      }(),
  ];
}
