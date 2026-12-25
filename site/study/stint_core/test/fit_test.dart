import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  testWidgets('a pair stacks when one does not fit its half, and either may '
      'change after', (tester) async {
    Widget pair(double second) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 208,
          child: StintPair(
            first: const SizedBox(key: ValueKey('first'), height: 20),
            second: const SizedBox(key: ValueKey('second'), height: 20),
            measureFirst: const SizedBox(width: 150, height: 20),
            measureSecond: SizedBox(width: second, height: 20),
          ),
        ),
      ),
    );
    Rect of(String key) => tester.getRect(find.byKey(ValueKey(key)));

    await tester.pumpWidget(pair(60));
    expect(of('second').top, greaterThan(of('first').bottom));
    expect(of('first').width, 208);

    await tester.pumpWidget(pair(80));
    expect(tester.takeException(), isNull);
    expect(of('second').width, 208);
  });

  testWidgets('a pair side by side never cuts a label', (tester) async {
    Widget label(String key, String words) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        words,
        key: ValueKey(key),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 10),
      ),
    );
    RenderParagraph of(String key) =>
        tester.renderObject(find.byKey(ValueKey(key)));
    final placed = <bool>{};
    // The second needs 124: halves from a little under that to a little over.
    for (var tenth = -12; tenth <= 12; tenth++) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 2 * (124 + tenth / 10) + 8,
              child: StintPair(
                spacing: 8,
                first: label('first', 'Stop'),
                second: label('second', 'Switch now'),
              ),
            ),
          ),
        ),
      );
      final level =
          tester.getTopLeft(find.byKey(const ValueKey('first'))).dy ==
          tester.getTopLeft(find.byKey(const ValueKey('second'))).dy;
      placed.add(level);
      expect(of('second').didExceedMaxLines, isFalse, reason: '${tenth / 10}');
    }
    expect(placed, {true, false});
  });

  testWidgets('Columns stand level, and follow one that grows', (tester) async {
    final height = ValueNotifier(120.0);
    addTearDown(height.dispose);
    Future<void> show(TextDirection direction) => tester.pumpWidget(
      Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: StintColumns(
            minWidth: 100,
            spacing: 20,
            children: [
              // As a chart is: built for its width, with no height to ask for.
              LayoutBuilder(
                key: const ValueKey('first'),
                builder: (_, box) => SizedBox(height: box.maxWidth / 10),
              ),
              ValueListenableBuilder(
                key: const ValueKey('second'),
                valueListenable: height,
                builder: (_, value, _) => SizedBox(height: value),
              ),
            ],
          ),
        ),
      ),
    );
    Rect of(String key) => tester.getRect(find.byKey(ValueKey(key)));
    await show(TextDirection.ltr);
    expect(of('first'), const Rect.fromLTWH(0, 0, 390, 120));
    expect(of('second'), const Rect.fromLTWH(410, 0, 390, 120));
    height.value = 200;
    await tester.pump();
    expect(of('first').height, 200);
    expect(of('second').height, 200);
    await show(TextDirection.rtl);
    expect(of('first').left, 410);
    expect(of('second').left, 0);
  });

  testWidgets('A name longer than its part has room for grows less', (
    tester,
  ) async {
    Future<double> scaleOf(double scale, List<String> names) async {
      late double seen;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: StintFit(
            names: names,
            letters: 10,
            child: Builder(
              builder: (context) {
                seen = MediaQuery.textScalerOf(context).scale(1);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return seen;
    }

    // Ten letters, or five Chinese characters, have room for any size.
    expect(await scaleOf(2, ['Add entry', '添加记录项']), 2);
    // A longer one stops where it is as wide as ten letters at twice theirs.
    expect(await scaleOf(2, ['Add entry', 'Añadir registro']), 20 / 15);
    expect(await scaleOf(1, ['Añadir registro']), 1);
    // However long, it never sets smaller than the look's own size.
    expect(await scaleOf(1, ['Añadir un registro de tiempo']), 1);
  });
}
