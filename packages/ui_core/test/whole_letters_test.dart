import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _black = Color(0xFF000000);
const _words = 'gypsy jugglers pay every penny';

String get _fonts {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  return '$root/bin/cache/artifacts/material_fonts';
}

// A line as high as its font size, lower than Roboto's letters.
const _tight = TextStyle(
  inherit: false,
  fontFamily: 'Roboto',
  fontSize: 14,
  height: 1,
  leadingDistribution: TextLeadingDistribution.even,
  color: _black,
);

Widget _page(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: RepaintBoundary(
      child: SizedBox(
        width: 200,
        height: 80,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(width: 90, child: child),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final page = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final data = await tester.runAsync(() async {
    final image = await page.toImage(pixelRatio: 3);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes;
  });
  return data!.buffer.asUint8List();
}

// The strongest ink of each row of an image 600 pixels wide.
List<int> _rows(Uint8List pixels) => [
  for (var y = 0; y < pixels.length ~/ 2400; y++)
    [for (var x = 0; x < 600; x++) pixels[(y * 600 + x) * 4 + 3]]
        .reduce((a, b) => a > b ? a : b),
];

// What a cut label should look like: its words laid out the same, on a
// canvas that clips nothing.
class _Whole extends CustomPainter {
  const _Whole(this.text, this.maxLines);

  final Text text;
  final int maxLines;

  @override
  void paint(Canvas canvas, Size size) {
    TextPainter(
        text: TextSpan(text: text.data, style: text.style),
        textDirection: TextDirection.ltr,
        maxLines: maxLines,
        ellipsis: String.fromCharCode(0x2026),
      )
      ..layout(maxWidth: size.width)
      ..paint(canvas, Offset.zero)
      ..dispose();
  }

  @override
  bool shouldRepaint(_Whole old) => true;
}

Text _label(String words, {int maxLines = 1, Color color = _black}) => Text(
  words,
  maxLines: maxLines,
  overflow: TextOverflow.ellipsis,
  style: _tight.copyWith(color: color),
);

void main() {
  setUpAll(() async {
    final data = File('$_fonts/Roboto-Regular.ttf').readAsBytesSync();
    await (FontLoader(
      'Roboto',
    )..addFont(Future.value(ByteData.sublistView(data)))).load();
  });

  for (final lines in [1, 2]) {
    testWidgets(
      'a label cut after $lines lines keeps the feet of its letters',
      (tester) async {
        final label = _label('$_words $_words', maxLines: lines);
        await tester.pumpWidget(_page(label));
        final plain = await _pixels(tester);
        final size = tester.getSize(find.byType(Text));

        await tester.pumpWidget(
          _page(
            CustomPaint(
              painter: _Whole(label, lines),
              size: Size(90, size.height),
            ),
          ),
        );
        final whole = await _pixels(tester);

        await tester.pumpWidget(_page(RawWholeLetters(child: label)));
        expect(await _pixels(tester), whole);
        expect(tester.getSize(find.byType(Text)), size);

        // The fault it mends: the row under the label's box holds ink, and
        // without this widget it holds none.
        final under = ((20 + size.height) * 3).round();
        expect(_rows(plain)[under], 0);
        expect(_rows(whole)[under], greaterThan(100));
      },
    );
  }

  testWidgets('a label that fits is drawn as it was', (tester) async {
    for (final (words, lines) in [('gypsy', 1), ('gypsy jugglers', 2)]) {
      final label = _label(words, maxLines: lines);
      await tester.pumpWidget(_page(label));
      final plain = await _pixels(tester);
      await tester.pumpWidget(_page(RawWholeLetters(child: label)));
      expect(await _pixels(tester), plain);
    }
  });

  testWidgets('a cut label in a RawCapCenter is whole, and stands where it '
      'stood', (tester) async {
    Widget centred(Widget child) =>
        _page(RawCapCenter(capHeightFactor: 0.711, child: child));
    await tester.pumpWidget(centred(_label(_words)));
    final cut = _rows(await _pixels(tester));
    final box = tester.renderObject<RenderBox>(find.byType(Text));
    final at = MatrixUtils.transformPoint(
      box.getTransformTo(
        tester.renderObject(find.byType(RepaintBoundary).first),
      ),
      Offset.zero,
    ).dy;

    await tester.pumpWidget(
      _page(
        Transform.translate(
          offset: Offset(0, at - 20),
          child: RawWholeLetters(child: _label(_words)),
        ),
      ),
    );
    expect(cut, _rows(await _pixels(tester)));
  });

  testWidgets("a cut label's new color reaches the screen", (tester) async {
    late StateSetter set;
    var color = _black;
    await tester.pumpWidget(
      _page(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return RawWholeLetters(child: _label(_words, color: color));
          },
        ),
      ),
    );
    for (final next in [const Color(0xFFFF0000), const Color(0xFF0000FF)]) {
      set(() => color = next);
      await tester.pump();
      final pixels = await _pixels(tester);
      var red = 0, blue = 0;
      for (var i = 0; i < pixels.length; i += 4) {
        red += pixels[i];
        blue += pixels[i + 2];
      }
      expect(next.r > 0 ? red : blue, greaterThan(1000));
      expect(next.r > 0 ? blue : red, 0);
    }
  });

  testWidgets('words cut at the side stay inside their box', (tester) async {
    await tester.pumpWidget(
      _page(
        const RawWholeLetters(
          child: Text(
            _words,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: _tight,
          ),
        ),
      ),
    );
    final pixels = await _pixels(tester);
    const right = (20 + 90) * 3;
    var past = 0, feet = 0;
    for (var y = 0; y < 240; y++) {
      for (var x = 0; x < 600; x++) {
        final ink = pixels[(y * 600 + x) * 4 + 3];
        if (x >= right) past += ink;
        if (y >= (20 + 14) * 3) feet += ink;
      }
    }
    expect(past, 0);
    expect(feet, greaterThan(0));
  });

  testWidgets('no line shows below a box lower than its lines', (tester) async {
    final label = _label(_words, maxLines: 2);
    await tester.pumpWidget(_page(SizedBox(height: 20, child: label)));
    final plain = await _pixels(tester);
    await tester.pumpWidget(
      _page(SizedBox(height: 20, child: RawWholeLetters(child: label))),
    );
    expect(await _pixels(tester), plain);
  });

  testWidgets('a label with a semantics label is whole too', (tester) async {
    Text label(String? spoken) => Text(
      _words,
      semanticsLabel: spoken,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: _tight,
    );
    await tester.pumpWidget(_page(RawWholeLetters(child: label(null))));
    final whole = await _pixels(tester);
    await tester.pumpWidget(_page(RawWholeLetters(child: label('Payments'))));
    expect(await _pixels(tester), whole);
    expect(find.bySemanticsLabel('Payments'), findsOneWidget);
  });
}
