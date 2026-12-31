// The selected row with the focus on it.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

final _shot = GlobalKey();

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('keeps a background in ${brightness.name} mode', (t) async {
      await t.pumpWidget(
        RepaintBoundary(
          key: _shot,
          child: TermApp(
            brightness: brightness,
            debugShowCheckedModeBanner: false,
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TermListTile(
                      title: const Text('Ada'),
                      selected: true,
                      onTap: () {},
                    ),
                    TermListTile(title: const Text('Ben'), onTap: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      Future<(Color, Color)> look() async {
        final [chosen, other] = await _pixels(t, [
          for (final row in find.byType(TermListTile).evaluate())
            () {
              final box = row.renderObject! as RenderBox;
              return box.localToGlobal(box.size.center(Offset.zero));
            }(),
        ]);
        return (chosen, other);
      }

      await t.pumpAndSettle();
      final (bar, _) = await look();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final (chosen, other) = await look();
      expect(chosen, isNot(isSameColorAs(other)));
      expect(chosen, isNot(isSameColorAs(bar)));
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
