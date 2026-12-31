// A selected row that stands on its own.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

final _shot = GlobalKey();

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'its line stands before its text, not on it (${direction.name})',
      (t) async {
        await t.pumpWidget(
          RepaintBoundary(
            key: _shot,
            child: CivicApp(
              brightness: Brightness.light,
              debugShowCheckedModeBanner: false,
              home: Directionality(
                textDirection: direction,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: SizedBox(
                      width: 240,
                      child: CivicListRow(
                        title: const Text('Ada'),
                        selected: true,
                        onTap: () {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final action = CivicTheme.of(t.element(find.byType(CivicListRow)))
            .action;
        final row = t.getRect(find.byType(CivicListRow));
        final ltr = direction == TextDirection.ltr;
        final y = row.top + 4;
        final [before, on] = await _pixels(t, [
          Offset(ltr ? row.left - 6 : row.right + 5, y),
          Offset(ltr ? row.left + 1 : row.right - 2, y),
        ]);
        expect(before, isSameColorAs(action));
        expect(on, isNot(isSameColorAs(action)));
      },
    );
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
