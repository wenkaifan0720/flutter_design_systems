import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'roboto.dart';

// Arabic letters overlap where they join, and Flutter draws them one by one: in a colour to see through the join came out darker than the letters.
// Apple's text has one grey.
void main() {
  setUpAll(() async {
    await loadRoboto();
    final loader = FontLoader('Arabic for tests')
      ..addFont(
        File('../civic_ui/assets/fonts/NotoSansArabic-400.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    await loader.load();
  });

  const word = 'هذا الأسبوع';

  Widget app(
    Widget child, {
    required TextDirection way,
    bool desk = false,
    Color? pageColor,
  }) => GlassApp(
    debugShowCheckedModeBanner: false,
    pageColor: pageColor,
    builder: (context, child) => Directionality(
      textDirection: way,
      child: GlassDeviceScope(
        device: desk ? GlassDevice.desktop : GlassDevice.mobile,
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            fontFamily: roboto,
            fontFamilyFallback: ['Arabic for tests'],
          ),
          child: child!,
        ),
      ),
    ),
    home: child,
  );

  final list = ListView(
    children: const [
      GlassListSection(
        header: Text(word),
        footer: Text('$word '),
        children: [
          GlassListRow(
            title: Text('عالية'),
            subtitle: Text('$word  '),
            additionalInfo: Text('$word   '),
          ),
        ],
      ),
    ],
  );

  RenderParagraph words(WidgetTester t, String text) =>
      t.renderObject<RenderParagraph>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      );

  for (final night in [false, true]) {
    for (final desk in [false, true]) {
      testWidgets(
        'pale Arabic words have one grey where letters join'
        '${desk ? " with a Mac's sizes" : ''}${night ? ', in the dark' : ''}',
        (t) async {
          t.platformDispatcher.platformBrightnessTestValue = night
              ? Brightness.dark
              : Brightness.light;
          addTearDown(t.platformDispatcher.clearAllTestValues);
          final key = GlobalKey();
          await t.pumpWidget(
            RepaintBoundary(
              key: key,
              child: app(
                list,
                way: TextDirection.rtl,
                desk: desk,
                pageColor: night
                    ? const Color(0xFF000000)
                    : const Color(0xFFF2F2F7),
              ),
            ),
          );
          await t.pumpAndSettle();
          final image = (await t.runAsync(
            () =>
                (key.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary)
                    .toImage(pixelRatio: 4),
          ))!;
          addTearDown(image.dispose);
          final bytes = (await t.runAsync(
            () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
          ))!;
          double lightAt(int x, int y) {
            final at = 4 * (y * image.width + x);
            return (bytes.getUint8(at) +
                    bytes.getUint8(at + 1) +
                    bytes.getUint8(at + 2)) /
                3;
          }

          for (final text in [word, '$word ', '$word  ', '$word   ']) {
            final box = words(t, text),
                place = box.localToGlobal(Offset.zero) & box.size,
                seen = <int, int>{};
            for (var y = (place.top * 4).ceil(); y < place.bottom * 4; y++) {
              for (var x = (place.left * 4).ceil(); x < place.right * 4; x++) {
                final light = lightAt(x, y).round();
                seen[light] = (seen[light] ?? 0) + 1;
              }
            }
            // The ground is most of it, the letters' own colour the most of what differs from it well.
            final ground = seen.entries
                .reduce((a, b) => a.value >= b.value ? a : b)
                .key;
            final letters = seen.entries
                .where((e) => (e.key - ground).abs() > 50)
                .reduce((a, b) => a.value >= b.value ? a : b)
                .key;
            final beyond = seen.entries
                .where(
                  (e) => (e.key - ground).abs() > (letters - ground).abs() + 6,
                )
                .fold(0, (sum, e) => sum + e.value);
            expect(beyond, 0, reason: '"$text" on $ground in $letters: $seen');
          }
        },
      );
    }
  }

  testWidgets('in a page from left to right the colour stays as it is', (
    t,
  ) async {
    await t.pumpWidget(
      app(list, way: TextDirection.ltr, pageColor: const Color(0xFFF2F2F7)),
    );
    await t.pumpAndSettle();
    expect(words(t, word).text.style!.color, const Color(0x993C3C43));
    expect(words(t, '$word  ').text.style!.color, const Color(0x80000000));
  });

  testWidgets("on a page whose colour the app doesn't say it stays too", (
    t,
  ) async {
    await t.pumpWidget(app(list, way: TextDirection.rtl));
    await t.pumpAndSettle();
    expect(words(t, word).text.style!.color, const Color(0x993C3C43));
    // A card's is known.
    expect(words(t, '$word  ').text.style!.color!.a, 1);
  });
}
