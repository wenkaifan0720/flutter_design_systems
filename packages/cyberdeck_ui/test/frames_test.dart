// Every line style on every corner style, at twice the pixels: a frame's
// brackets, a hero card's inner wall and a doubled edge's second line follow
// the part's own outline, inset evenly, so frame and panel agree
// (goldens/frames, recorded for the sheets).
@Tags(['goldens'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show RawCornerStyle, cyberdeckRegisteredFamily;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/')
          ? family
          : cyberdeckRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Widget _cell(RawCornerStyle corners) => Padding(
  padding: const EdgeInsets.all(12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(corners.name.toUpperCase()),
      const SizedBox(height: 8),
      CyberdeckCard(
        hero: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hero card'),
            const SizedBox(height: 8),
            Row(
              children: [
                CyberdeckButton.primary(
                  onPressed: () {},
                  child: const Text('Open'),
                ),
                const SizedBox(width: 8),
                CyberdeckButton(onPressed: () {}, child: const Text('Sheet')),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      CyberdeckCard(
        child: Row(
          children: [
            CyberdeckChip(
              label: const Text('Reading'),
              selected: true,
              onSelected: (_) {},
            ),
            const SizedBox(width: 8),
            CyberdeckChip(label: const Text('Read'), onSelected: (_) {}),
            const SizedBox(width: 8),
            const CyberdeckTag(label: Text('Tag')),
          ],
        ),
      ),
    ],
  ),
);

void main() {
  setUpAll(_loadFonts);

  for (final line in CyberdeckLineStyle.values) {
    for (final brightness in Brightness.values) {
      final name = '${line.name}_${brightness.name}';
      testWidgets('$name: frames agree on every corner style', (tester) async {
        tester.view.physicalSize = const Size(1440, 900) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final colors = brightness == Brightness.dark
            ? CyberdeckColors.night
            : CyberdeckColors.day;
        await tester.pumpWidget(
          CyberdeckApp(
            debugShowCheckedModeBanner: false,
            brightness: brightness,
            home: Builder(
              builder: (context) => ColoredBox(
                color: colors.background,
                child: Wrap(
                  children: [
                    for (final corners in RawCornerStyle.values)
                      SizedBox(
                        width: 360,
                        child: CyberdeckTheme(
                          data: CyberdeckThemeData(
                            colors: colors,
                            cutStyle: corners,
                            lineStyle: line,
                          ),
                          child: _cell(corners),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        if (_recorded) {
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/frames/$name.png'),
          );
        }
      });
    }
  }
}
