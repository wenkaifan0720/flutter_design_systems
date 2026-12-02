// Each lamp form in the corners that hold one: a navigation key's, on the
// strip and the rail, and a latching icon button's, at Appliance's density,
// the compact one and round, by day and by night at twice the pixels
// (goldens/lamps). A round dot draws as before; a pill or a bar keeps clear
// of the glyph.
library;

import 'dart:convert';
import 'dart:io';

import 'package:appliance_ui/appliance_parts.dart';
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
          : applianceRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

const _places = [
  ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
  ApplianceDestination(icon: Icon(LucideIcons.store), label: Text('Shop')),
  ApplianceDestination(
    icon: Icon(LucideIcons.shoppingBasket),
    label: Text('Basket'),
    badge: '3',
  ),
  ApplianceDestination(
    icon: Icon(LucideIcons.settings),
    label: Text('Settings'),
  ),
];

Widget _keys({ApplianceStyle? style}) => Row(
  children: [
    for (final (i, icon) in const [
      LucideIcons.timer,
      LucideIcons.power,
      LucideIcons.bell,
      LucideIcons.lock,
    ].indexed) ...[
      ApplianceIconButton(
        icon: Icon(icon),
        semanticLabel: 'Key $i',
        selected: i.isEven,
        onPressed: () {},
        style: style,
      ),
      const SizedBox(width: 12),
    ],
  ],
);

Widget _panel(ApplianceThemeData theme) => ApplianceScreen(
  body: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApplianceNavigationBar(
          destinations: _places,
          selectedIndex: 0,
          onSelected: (_) {},
        ),
        const SizedBox(height: 16),
        _keys(),
        const SizedBox(height: 16),
        ApplianceTheme(
          data: theme.copyWith(density: ApplianceDensity.compact),
          child: _keys(),
        ),
        const SizedBox(height: 16),
        _keys(
          style: ApplianceIconButton.styleFrom(shape: const CircleBorder()),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 240,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ApplianceNavigationRail(
              destinations: _places.take(3).toList(),
              selectedIndex: 1,
              onSelected: (_) {},
            ),
          ),
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);

  for (final form in ApplianceLampForm.values) {
    for (final brightness in Brightness.values) {
      final name = '${form.name}_${brightness.name}';
      testWidgets(
        '${form.name} lamps by ${brightness.name} match their golden',
        (tester) async {
          tester.view.physicalSize = const Size(780, 1040);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme =
              (brightness == Brightness.dark
                      ? ApplianceThemeData.dark()
                      : ApplianceThemeData.light())
                  .copyWith(lamp: ApplianceLampStyle(form: form));
          await tester.pumpWidget(
            ApplianceApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: _panel(theme),
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/lamps/$name.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
