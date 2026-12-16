// Arabic, Persian and Urdu are drawn in the bundled Kufi: every letter and
// both sets of Arabic figures leave ink. A line of any style is as tall in
// them as in Jost, alone or mixed with Latin, so a key, a field and a list
// row keep their size, at 100% and at 200% text.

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

// The ink of each of [glyphs], set one to a cell.
Future<List<int>> _ink(WidgetTester tester, String glyphs) async {
  final cells = glyphs.characters.toList();
  tester.view
    ..physicalSize = Size(cells.length * 40.0 + 80, 200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    host(
      RepaintBoundary(
        key: key,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in cells)
                SizedBox(
                  width: 40,
                  height: 48,
                  child: Center(
                    child: Text(
                      c,
                      style: const TextStyle(
                        fontFamily: streamlineFontFamily,
                        fontFamilyFallback: streamlineFontFamilyFallback,
                        package: streamlineFontPackage,
                        fontSize: 24,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!;
  }))!;
  final width = boundary.size.width.toInt();
  return [
    for (var i = 0; i < cells.length; i++)
      [
        for (var y = 0; y < 48; y++)
          for (var x = i * 40; x < i * 40 + 40; x++)
            if (bytes.getUint8((y * width + x) * 4) < 128) 1,
      ].length,
  ];
}

void main() {
  setUpAll(streamlineLoadFonts);

  for (final MapEntry(key: script, value: glyphs) in _letters.entries) {
    testWidgets('every letter of $script leaves ink', (tester) async {
      final ink = await _ink(tester, glyphs);
      final cells = glyphs.characters.toList();
      for (var i = 0; i < cells.length; i++) {
        expect(ink[i], greaterThan(8), reason: '${cells[i]} is drawn');
      }
    });
  }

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
