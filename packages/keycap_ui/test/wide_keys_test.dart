// Every profile's top on a narrow key and a wide one (over 200 px), light
// caps and dark, by day and by night, at twice the pixels: a wide key
// shades as one face, with no spot at its middle (goldens/wide, recorded
// for the sheets).
@Tags(['goldens'])
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import '../example/lib/presets/keycap_presets.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

const _profiles = {
  'classic': KeycapProfile.classic,
  'low_sculpted': KeycapProfile.lowSculpted,
  'oem': KeycapProfile.oem,
  'sa': KeycapProfile.sa,
  'dsa': KeycapProfile.dsa,
  'xda': KeycapProfile.xda,
  'chiclet': KeycapProfile.chiclet,
};

Widget _row(String name, KeycapThemeData theme) => KeycapTheme(
  data: theme,
  child: Padding(
    padding: const EdgeInsets.all(8),
    child: Row(
      children: [
        SizedBox(width: 110, child: Text(name)),
        KeycapButton(onPressed: () {}, child: const Text('Go')),
        const SizedBox(width: 12),
        SizedBox(
          width: 240,
          child: KeycapButton(onPressed: () {}, child: const Text('New note')),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 240,
          child: KeycapButton.modifier(
            onPressed: () {},
            child: const Text('About'),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 240,
          child: KeycapButton.accent(
            onPressed: () {},
            child: const Text('Publish'),
          ),
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(keycapLoadFonts);

  for (final brightness in Brightness.values) {
    for (final caps in const ['light', 'dark']) {
      final name = '${caps}_caps_${brightness.name}';
      testWidgets('$name: every profile shades a wide key whole', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1000, 460) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final base = caps == 'light'
            ? KeycapThemeData.of(brightness)
            : arcadeStyle(arcadePalette(brightness), brightness);
        await tester.pumpWidget(
          KeycapApp(
            debugShowCheckedModeBanner: false,
            theme: base,
            darkTheme: base,
            brightness: brightness,
            home: ColoredBox(
              color: base.colors.background,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final MapEntry(:key, :value) in _profiles.entries)
                    _row(key, base.copyWith(profile: value)),
                ],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        if (_recorded) {
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/wide/$name.png'),
          );
        }
      });
    }
  }
}
