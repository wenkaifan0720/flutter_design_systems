// Every part that says a status by its colour says it in a glyph too, in
// every palette: in a one-ink palette (mono, phosphor, amber) every tone is
// the words' ink, so the glyph is what tells them apart. A toned tag writes
// its tone's glyph before its words, a success, warning or error badge
// before its count, and a meter past its warning `!` (past full `✗`)
// after its reading.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'palettes.dart';
import 'support/plain_page.dart';

Widget _in(String palette, Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  home: TermTheme(
    data: termPreset(palette, Brightness.dark),
    child: Align(alignment: Alignment.topLeft, child: child),
  ),
);

const _glyphs = ['·', 'i', '✓', '!', '✗'];

List<String> _texts(WidgetTester tester, Finder of) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(of: of, matching: find.byType(Text)),
  ))
    t.data ?? '',
];

void main() {
  setUpAll(loadFaces);

  for (final palette in termPalettes) {
    testWidgets(
      '${palette.id}: a toned tag wears its glyph, a plain one none',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(900, 600);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _in(
            palette.id,
            Wrap(
              children: [
                for (final tone in TermTone.values)
                  TermTag(
                    label: const Text('prod'),
                    tone: tone,
                    key: ValueKey<Object>(tone),
                  ),
              ],
            ),
          ),
        );
        final seen = <String>{};
        for (final tone in TermTone.values) {
          final texts = _texts(tester, find.byKey(ValueKey<Object>(tone)));
          if (tone == TermTone.neutral) {
            expect(texts.where(_glyphs.contains), isEmpty, reason: tone.name);
          } else {
            expect(
              texts.first,
              tone.glyphOf(TermGlyphs.standard),
              reason: tone.name,
            );
          }
          expect(
            seen.add(texts.join(' ')),
            isTrue,
            reason: '${tone.name} reads as another',
          );
        }
      },
    );

    testWidgets('${palette.id}: a status badge wears its glyph', (
      tester,
    ) async {
      await tester.pumpWidget(
        _in(
          palette.id,
          Wrap(
            children: [
              for (final tone in TermTone.values)
                TermBadge(count: 3, tone: tone, key: ValueKey<Object>(tone)),
            ],
          ),
        ),
      );
      for (final tone in TermTone.values) {
        final want = switch (tone) {
          TermTone.success ||
          TermTone.warning ||
          TermTone.error => '${tone.glyphOf(TermGlyphs.standard)} 3',
          _ => '3',
        };
        expect(_texts(tester, find.byKey(ValueKey<Object>(tone))), [
          want,
        ], reason: tone.name);
      }
    });

    testWidgets('${palette.id}: a meter past its warning says so in a glyph', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _in(
          palette.id,
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TermMeter(
                key: ValueKey('ok'),
                value: 0.5,
                label: Text('disk'),
                high: 0.8,
                full: 0.95,
              ),
              TermMeter(
                key: ValueKey('high'),
                value: 0.85,
                label: Text('disk'),
                high: 0.8,
                full: 0.95,
              ),
              TermMeter(
                key: ValueKey('full'),
                value: 0.97,
                label: Text('disk'),
                high: 0.8,
                full: 0.95,
              ),
            ],
          ),
        ),
      );
      List<String> marks(String k) => _texts(
        tester,
        find.byKey(ValueKey(k)),
      ).where(_glyphs.contains).toList();
      expect(marks('ok'), isEmpty);
      expect(marks('high'), ['!']);
      expect(marks('full'), ['✗']);
    });
  }
}
