/// An app's own glyphs: an `IconData` from a font of the app's draws in a
/// part where an `ExpressiveSymbols` glyph does, at the same size and in the
/// same ink, and takes the same fill when the part is chosen: a variable face
/// with a FILL axis fills, a static face stays as drawn. No part throws.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

// The capital A of a static face (Jost, which has no FILL axis), loaded under
// a family of the app's own, as an app's icon font is.
const IconData _own = IconData(0x41, fontFamily: 'AppGlyphs');
const IconData _symbol = ExpressiveSymbols.star;

Future<void> _loadOwnFont() async {
  final loader = FontLoader('AppGlyphs')
    ..addFont(rootBundle.load('assets/fonts/Jost-400.ttf'));
  await loader.load();
}

/// The style [glyph] is drawn in, and the box it takes.
({TextStyle style, Size box}) _drawn(WidgetTester tester, IconData glyph) {
  final icon = find.byIcon(glyph);
  expect(icon, findsOneWidget);
  final text = tester.widget<RichText>(
    find.descendant(of: icon, matching: find.byType(RichText)),
  );
  return (style: text.text.style!, box: tester.getSize(icon));
}

Future<void> _pump(WidgetTester tester, Widget part) async {
  await tester.pumpWidget(ExpressiveApp(home: Center(child: part)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadOwnFont);

  // The parts that fill their glyph when chosen are drawn chosen too; a chosen
  // filter chip shows its check in the glyph's place, so the assist chip shows
  // a chip's glyph.
  final chooses = {
    'icon toggle button',
    'filled icon toggle button',
    'navigation bar',
  };
  final parts = <String, Widget Function(IconData glyph, bool chosen)>{
    'icon button': (glyph, chosen) => ExpressiveIconButton(
      Icon(glyph),
      onPressed: () {},
      semanticLabel: 'Star',
    ),
    'icon toggle button': (glyph, chosen) => ExpressiveIconToggleButton(
      Icon(glyph),
      value: chosen,
      onChanged: (_) {},
      semanticLabel: 'Star',
    ),
    'filled icon toggle button': (glyph, chosen) =>
        ExpressiveIconToggleButton.filled(
          Icon(glyph),
          value: chosen,
          onChanged: (_) {},
          semanticLabel: 'Star',
        ),
    'navigation bar': (glyph, chosen) => SizedBox(
      width: 400,
      child: ExpressiveNavigationBar(
        destinations: [
          ExpressiveNavItem(Icon(glyph), const Text('Starred')),
          const ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
        ],
        selectedIndex: chosen ? 0 : 1,
        onDestinationSelected: (_) {},
      ),
    ),
    'assist chip': (glyph, chosen) => ExpressiveChip(
      const Text('Starred'),
      icon: Icon(glyph),
      onPressed: () {},
    ),
    'filled button': (glyph, chosen) => ExpressiveFilledButton(
      onPressed: () {},
      icon: Icon(glyph),
      child: const Text('Star'),
    ),
  };

  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final chosen in [false, if (chooses.contains(name)) true]) {
      testWidgets(
        'an own glyph in a ${chosen ? 'chosen ' : ''}$name draws as a symbol does',
        (tester) async {
          await _pump(tester, part(_symbol, chosen));
          final symbol = _drawn(tester, _symbol);
          await _pump(tester, part(_own, chosen));
          final own = _drawn(tester, _own);
          expect(tester.takeException(), isNull);
          expect(own.style.fontFamily, 'AppGlyphs');
          expect(own.box, symbol.box, reason: 'the part\'s glyph box');
          expect(own.style.fontSize, symbol.style.fontSize);
          expect(own.style.color, symbol.style.color);
          // The same axes: FILL 1 when the part fills its glyph, which a static
          // face leaves as drawn.
          expect(own.style.fontVariations, symbol.style.fontVariations);
          // ignore: avoid_print
          print(
            'CENSUS own glyph $name ${chosen ? 'chosen' : 'rest'}: '
            '${own.box.width.toStringAsFixed(0)} box, size ${own.style.fontSize}, '
            'ink ${own.style.color}, axes ${own.style.fontVariations}',
          );
        },
      );
    }
  }
}
