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
}
