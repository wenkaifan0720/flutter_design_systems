// The theme's print and pen reach the drawings that kept values of their own: a bar chart's hard shadows fall as far as
// the print does, and a thought's cloud is drawn in the theme's pen.
import 'dart:typed_data';

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ByteData> _draw(
  WidgetTester tester,
  ComicThemeData theme,
  Widget child,
) async {
  tester.view.physicalSize = const Size(400, 300);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    ComicApp(
      home: ComicTheme(
        data: theme,
        child: Center(
          child: RepaintBoundary(key: key, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final data = await tester.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return data!;
}

bool _same(ByteData a, ByteData b) {
  if (a.lengthInBytes != b.lengthInBytes) return false;
  for (var i = 0; i < a.lengthInBytes; i++) {
    if (a.getUint8(i) != b.getUint8(i)) return false;
  }
  return true;
}

/// How many pixels are [color], or as good as.
int _count(ByteData data, Color color) {
  final want = [color.r, color.g, color.b].map((v) => (v * 255).round());
  var n = 0;
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    var far = 0;
    for (final (c, v) in want.indexed) {
      far += (data.getUint8(i + c) - v).abs();
    }
    if (far < 6 && data.getUint8(i + 3) > 250) n++;
  }
  return n;
}

const _chart = SizedBox(
  width: 300,
  child: ComicBarChart(
    series: [
      ComicChartSeries('Sales', [3, 5, 4]),
    ],
    labels: ['Mon', 'Tue', 'Wed'],
    semanticLabel: 'Sales',
  ),
);

void main() {
  testWidgets("a bar chart's shadows follow the theme's print", (tester) async {
    final theme = ComicThemeData.offset();
    const plate = Color(0xFF12B4C8);
    Future<int> shown(ComicPrint print) async => _count(
      await _draw(tester, theme.copyWith(print: print), _chart),
      plate,
    );
    final none = await shown(const ComicPrint(depth: 0, plate: plate));
    final own = await shown(const ComicPrint(depth: 1, plate: plate));
    final deep = await shown(const ComicPrint(depth: 2, plate: plate));
    expect(none, 0);
    expect(own, greaterThan(0));
    expect(deep, greaterThan(own * 1.5));
  });

  for (final (name, words) in [
    ('of words', const ComicThought(Text('Hm.'))),
    ('of a widget', const ComicThought(SizedBox(width: 40, height: 16))),
  ]) {
    testWidgets("a thought $name is drawn in the theme's pen", (tester) async {
      final theme = ComicThemeData.offset();
      final own = await _draw(tester, theme, words);
      final size = tester.getSize(find.byType(ComicThought));
      final heavy = await _draw(
        tester,
        theme.copyWith(pen: const ComicPen(weight: 5)),
        words,
      );
      // The line is 2.5 heavier on every side.
      expect(
        tester.getSize(find.byType(ComicThought)),
        Size(size.width + 5, size.height + 5),
      );
      expect(_same(own, heavy), isFalse);
      final brush = await _draw(
        tester,
        theme.copyWith(pen: ComicPen.brush),
        words,
      );
      expect(_same(own, brush), isFalse);
    });
  }
}
