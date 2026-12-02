// One app style on every part, through the theme alone, as an app makes
// Appliance its own (12-01): keys, fields and selectors 40 high, choices 28
// (their targets stay 40), every face cornered 12 with a 2 px side, by day
// and by night at twice the pixels (goldens/app_style), beside Appliance's
// own.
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

/// The app's one style: 12 corners, a 2 px side, and a height where given.
ApplianceStyle _app(ApplianceColors c, {double? height}) => ApplianceStyle(
  shape: const WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  ),
  side: WidgetStatePropertyAll(BorderSide(color: c.printMuted, width: 2)),
  fixedSize: height == null
      ? null
      : WidgetStatePropertyAll(Size.fromHeight(height)),
);

ApplianceThemeData _styled(ApplianceThemeData t) {
  final control = _app(t.colors, height: 40);
  final choice = _app(t.colors, height: 28);
  final face = _app(t.colors);
  return t.copyWith(
    buttonStyle: control,
    filledButtonStyle: control,
    iconButtonStyle: control,
    textFieldStyle: control,
    selectStyle: control,
    selectorStyle: control,
    tabBarStyle: control,
    stepperStyle: control,
    toggleStyle: choice,
    chipStyle: choice,
    sliderStyle: face,
    panelStyle: face,
    listTileStyle: face,
    tagStyle: face,
    avatarStyle: face,
    progressStyle: face,
    navigationStyle: face,
  );
}

const _gap = SizedBox(width: 12, height: 12);

Widget _board() => ApplianceScreen(
  body: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ApplianceButton(onPressed: () {}, child: const Text('Cancel')),
            _gap,
            ApplianceButton.filled(
              onPressed: () {},
              child: const Text('Start'),
            ),
            _gap,
            ApplianceIconButton(
              icon: const Icon(LucideIcons.timer),
              semanticLabel: 'Timer',
              onPressed: () {},
            ),
          ],
        ),
        _gap,
        Row(
          children: [
            ApplianceCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Eco',
            ),
            _gap,
            ApplianceCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Quiet',
            ),
            _gap,
            ApplianceSwitch(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'On',
            ),
            _gap,
            ApplianceSwitch(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Off',
            ),
          ],
        ),
        ApplianceRadioGroup<int>(
          options: const [0, 1],
          value: 0,
          labelOf: (i) => i == 0 ? 'Bake' : 'Grill',
          onChanged: (_) {},
          direction: Axis.horizontal,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, word) in const [
              'Daily',
              'Weekly',
              'Monthly',
            ].indexed)
              ApplianceChip(Text(word), selected: i == 1, onSelected: (_) {}),
          ],
        ),
        _gap,
        ApplianceSegmentedButton<int>(
          segments: const [
            ApplianceSegment(value: 0, label: Text('List')),
            ApplianceSegment(value: 1, label: Text('Grid')),
            ApplianceSegment(value: 2, label: Text('Map')),
          ],
          value: 1,
          onChanged: (_) {},
        ),
        _gap,
        ApplianceTabBar<int>(
          tabs: const [
            ApplianceSegment(value: 0, label: Text('Today')),
            ApplianceSegment(value: 1, label: Text('Week')),
          ],
          value: 0,
          onChanged: (_) {},
        ),
        _gap,
        const ApplianceTextField(hintText: 'Search recipes'),
        _gap,
        ApplianceSelect<int>(
          items: const [
            ApplianceSelectItem(value: 0, label: Text('Fan oven')),
            ApplianceSelectItem(value: 1, label: Text('Grill')),
          ],
          value: 0,
          onChanged: (_) {},
          semanticLabel: 'Mode',
        ),
        _gap,
        Row(
          children: [
            ApplianceStepper(
              value: 4,
              onChanged: (_) {},
              semanticLabel: 'Eggs',
            ),
            _gap,
            Expanded(
              child: ApplianceSlider(
                value: 0.6,
                onChanged: (_) {},
                semanticLabel: 'Heat',
              ),
            ),
          ],
        ),
        _gap,
        ApplianceListGroup(
          children: [
            ApplianceListTile(title: const Text('Kettle'), onTap: () {}),
            ApplianceListTile(
              title: const Text('Toaster'),
              selected: true,
              onTap: () {},
            ),
          ],
        ),
        _gap,
        const Row(
          children: [
            ApplianceAvatar(name: 'Ada Lovelace'),
            _gap,
            ApplianceTag(Text('Ready')),
            _gap,
            Expanded(child: ApplianceProgressBar(value: 0.4)),
          ],
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);

  for (final (name, make) in [
    ('own', (ApplianceThemeData t) => t),
    ('app', _styled),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$name style by ${brightness.name} matches its golden',
        (tester) async {
          tester.view.physicalSize = const Size(780, 1640);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme = make(
            brightness == Brightness.dark
                ? ApplianceThemeData.dark()
                : ApplianceThemeData.light(),
          );
          await tester.pumpWidget(
            ApplianceApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: _board(),
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile(
              'goldens/app_style/${name}_${brightness.name}.png',
            ),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
