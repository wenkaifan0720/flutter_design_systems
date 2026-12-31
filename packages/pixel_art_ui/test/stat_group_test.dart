import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  setUpAll(pixelLoadFonts);

  Future<void> show(
    WidgetTester tester,
    List<String> numbers, {
    // The first number is large here, the last one small.
    double width = 520,
    bool grouped = true,
    double scale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(1400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final number in numbers)
            Expanded(
              child: PixelStat(label: 'Total', value: number),
            ),
        ],
      ),
    );
    await tester.pumpWidget(
      PixelApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Center(
          child: SizedBox(
            width: width,
            child: grouped ? PixelStatGroup(child: row) : row,
          ),
        ),
      ),
    );
  }

  double sizeOf(WidgetTester tester, String number) => tester
      .renderObject<RenderParagraph>(find.text(number))
      .text
      .style!
      .fontSize!;

  List<double> sizes(WidgetTester tester, List<String> numbers) => [
    for (final number in numbers) sizeOf(tester, number),
  ];

  const numbers = [r'$12,400', r'$310', '15h 45m'];

  testWidgets('the numbers of a group have one size, that of the smallest', (
    tester,
  ) async {
    await show(tester, numbers, grouped: false);
    final alone = sizes(tester, numbers);
    expect(alone.toSet().length, greaterThan(1));
    final least = alone.reduce((a, b) => a < b ? a : b);
    await show(tester, numbers);
    expect(sizes(tester, numbers), [least, least, least]);
    expect(tester.takeException(), isNull);
    // Where all have room, each is as large as alone.
    await show(tester, numbers, width: 1200, grouped: false);
    final roomy = sizes(tester, numbers);
    await show(tester, numbers, width: 1200);
    expect(sizes(tester, numbers), roomy);
    expect(roomy.toSet(), {alone[1]});
  });

  testWidgets('the tiles of a group are equally high and as high as they '
      'need', (tester) async {
    for (final scale in [1.0, 1.5, 2.0]) {
      for (final width in [400.0, 520.0, 1000.0]) {
        await show(tester, numbers, width: width, scale: scale);
        final tiles = [
          for (var i = 0; i < 3; i++)
            tester.getRect(find.byType(PixelStat).at(i)),
        ];
        expect({for (final t in tiles) t.height}, hasLength(1));
        final inside = [
          for (final number in numbers)
            tester.getRect(find.text(number)).bottom,
        ].reduce((a, b) => a > b ? a : b);
        expect(tiles.first.bottom, greaterThanOrEqualTo(inside));
        final alone = <double>[];
        for (final number in numbers) {
          alone.add(tester.getRect(find.text(number)).height);
        }
        expect(alone.toSet(), hasLength(1), reason: '$width at $scale');
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('a number that grows, shrinks or goes takes the others with it', (
    tester,
  ) async {
    await show(tester, ['12', '34'], width: 360);
    final large = sizeOf(tester, '34');
    await show(tester, ['1,234,567', '34'], width: 360);
    final small = sizeOf(tester, '34');
    expect(small, lessThan(large));
    expect(sizeOf(tester, '1,234,567'), small);
    await show(tester, ['12', '34'], width: 360);
    expect(sizes(tester, ['12', '34']), [large, large]);
    await show(tester, ['1,234,567', '34'], width: 360);
    await show(tester, ['34'], width: 360);
    expect(sizeOf(tester, '34'), large);
  });

  testWidgets('a number that runs does not move the others back and forth', (
    tester,
  ) async {
    const wide = '44 MWM', narrow = '44 ilt';
    // The least width at which the number beside [value] is at its largest.
    Future<double> leastFor(String value) async {
      var no = 200.0, yes = 1300.0;
      await show(tester, [value, '7'], width: yes);
      final largest = sizeOf(tester, '7');
      while (yes - no > 1) {
        final width = (no + yes) / 2;
        await show(tester, [value, '7'], width: width);
        sizeOf(tester, '7') == largest ? yes = width : no = width;
      }
      return yes;
    }

    final roomy = await leastFor(wide), tight = await leastFor(narrow);
    expect(roomy, greaterThan(tight + 4));
    // Here the narrow value just fits at the larger size and the wide one
    // doesn't.
    final width = tight + 4;
    await show(tester, [wide, '7'], width: width);
    final before = sizeOf(tester, '7');
    for (final value in [narrow, wide, narrow]) {
      await show(tester, [value, '7'], width: width);
      expect(sizeOf(tester, '7'), before, reason: value);
    }
  });
}
