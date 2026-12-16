// Arabic, Persian and Urdu are drawn in the bundled Kufi: every letter and
// both sets of Arabic figures. A line of any style is as tall in them as in
// Jost, alone or mixed with Latin, so a key, a field and a list row keep
// their size, at 100% and at 200% text.

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

const _letters = {
  'Arabic': 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي،؛؟',
  'Persian': 'پچژگکی',
  'Urdu': 'ٹڈڑںےۓھ',
  'Arabic figures': '٠١٢٣٤٥٦٧٨٩٪',
  'Persian and Urdu figures': '۰۱۲۳۴۵۶۷۸۹',
};

const _english = 'Save the map';
const _arabic = 'حفظ الخريطة';
const _mixed = 'Save · حفظ الخريطة';

// The picture of each of [glyphs], set large, one to a cell, and last that of
// an empty cell. Without [kufi] the bundled Kufi is not asked: what a letter
// that no font has looks like.
Future<List<Uint8List>> _pictures(
  WidgetTester tester,
  String glyphs, {
  bool kufi = true,
}) async {
  const cell = Size(96, 144);
  final cells = [...glyphs.characters, ''];
  tester.view
    ..physicalSize = Size(cells.length * cell.width, cell.height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final keys = [for (final _ in cells) GlobalKey()];
  await tester.pumpWidget(
    host(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, c) in cells.indexed)
            RepaintBoundary(
              key: keys[i],
              child: Container(
                width: cell.width,
                height: cell.height,
                color: const Color(0xFFFFFFFF),
                alignment: Alignment.center,
                child: Text(
                  c,
                  style: TextStyle(
                    fontFamily: streamlineFontFamily,
                    // Empty, not null: null takes the theme's.
                    fontFamilyFallback: kufi
                        ? streamlineFontFamilyFallback
                        : const [],
                    package: streamlineFontPackage,
                    fontSize: 72,
                    color: const Color(0xFF000000),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (await tester.runAsync(() async {
    final pictures = <Uint8List>[];
    for (final key in keys) {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
      pictures.add((await image.toByteData())!.buffer.asUint8List());
      image.dispose();
    }
    return pictures;
  }))!;
}

// The [glyphs] the bundled fonts do not draw: those that leave their cell
// empty, or look as they do without the Kufi. How many pixels a letter covers
// is the platform's own affair.
Future<String> _undrawn(WidgetTester tester, String glyphs) async {
  final shown = await _pictures(tester, glyphs);
  final missing = await _pictures(tester, glyphs, kufi: false);
  return [
    for (final (i, c) in glyphs.characters.indexed)
      if (listEquals(shown[i], shown.last) || listEquals(shown[i], missing[i]))
        c,
  ].join();
}

void main() {
  setUpAll(streamlineLoadFonts);

  for (final MapEntry(key: script, value: glyphs) in _letters.entries) {
    testWidgets('every letter of $script is drawn', (tester) async {
      expect(await _undrawn(tester, glyphs), isEmpty);
    });
  }

  testWidgets('a letter the fonts lack is told from one they have', (
    tester,
  ) async {
    // A Hebrew letter, a space and an Arabic one.
    expect(await _undrawn(tester, '\u05D0 \u0628'), '\u05D0 ');
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('at ${(scale * 100).toInt()}% a line is as tall in Arabic '
        'as in Jost, in every style', (tester) async {
      late StreamlineTextTheme type;
      await tester.pumpWidget(
        host(
          textScale: scale,
          Builder(
            builder: (context) {
              type = StreamlineTheme.of(context).textTheme;
              return const SizedBox();
            },
          ),
        ),
      );
      final styles = {
        'display': type.display,
        'title': type.title,
        'heading': type.heading,
        'body': type.body,
        'label': type.label,
        'small': type.small,
        'overline': type.overline,
        'legend': type.legend,
      };
      for (final MapEntry(key: name, value: style) in styles.entries) {
        await tester.pumpWidget(
          host(
            textScale: scale,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final words in [_english, _arabic, _mixed])
                  Text(words, style: style, maxLines: 1),
              ],
            ),
          ),
        );
        final english = tester.getSize(find.text(_english)).height;
        expect(
          tester.getSize(find.text(_arabic)).height,
          english,
          reason: name,
        );
        expect(tester.getSize(find.text(_mixed)).height, english, reason: name);
      }
    });

    testWidgets('at ${(scale * 100).toInt()}% a key, a field and a list row '
        'are as tall in Arabic as in English', (tester) async {
      Future<List<double>> sizes(String words, {bool rtl = false}) async {
        final key = GlobalKey();
        final field = GlobalKey();
        final row = GlobalKey();
        await tester.pumpWidget(
          host(
            textScale: scale,
            rtl: rtl,
            SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StreamlineButton.primary(
                    key: key,
                    onPressed: () {},
                    child: Text(words),
                  ),
                  StreamlineTextField(
                    key: field,
                    label: words,
                    hintText: words,
                  ),
                  StreamlineListTile(
                    key: row,
                    title: Text(words),
                    subtitle: Text(words),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return [
          for (final k in [key, field, row])
            tester.getSize(find.byKey(k)).height,
        ];
      }

      final english = await sizes(_english);
      expect(await sizes(_arabic, rtl: true), english);
      expect(await sizes(_mixed, rtl: true), english);
    });
  }
}
