// One app style on every part, through the theme alone, as an app makes
// Brutal its own (12-01): keys, fields, selectors and chips 40 high, choices 28
// (their targets stay 40), every face cornered 12 with a 2 px side, by day
// and by night at twice the pixels (goldens/app_style), beside Brutal's own.
library;

import 'dart:convert';
import 'dart:io';

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : brutalRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// The app's one style: 12 corners, a 2 px side, and a height where given.
BrutalStyle _app(BrutalColors c, {double? height}) => BrutalStyle(
  shape: const WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  ),
  side: WidgetStatePropertyAll(BorderSide(color: c.textMuted, width: 2)),
  fixedSize: height == null
      ? null
      : WidgetStatePropertyAll(Size.fromHeight(height)),
);

BrutalThemeData _styled(BrutalThemeData t) {
  final control = _app(t.colors, height: 40);
  final choice = _app(t.colors, height: 28);
  final face = _app(t.colors);
  return t.copyWith(
    framedButtonStyle: control,
    filledButtonStyle: control,
    iconButtonStyle: control,
    textFieldStyle: control,
    segmentedButtonStyle: control,
    stepperStyle: control,
    checkboxStyle: _app(t.colors)
        .copyWith(fixedSize: const WidgetStatePropertyAll(Size.square(28))),
    switchStyle: choice,
    chipStyle: control,
    toggleGroupStyle: control,
    sliderStyle: face,
    listGroupStyle: face,
    tagStyle: face,
    avatarStyle: face,
    progressBarStyle: face,
  );
}

const _gap = SizedBox(width: 12, height: 12);

Widget _board() => BrutalScaffold(
  showNavigation: false,
  body: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BrutalButton(onPressed: () {}, child: const Text('Cancel')),
            _gap,
            BrutalButton.filled(onPressed: () {}, child: const Text('Book')),
            _gap,
            BrutalIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              tooltip: 'More',
              onPressed: () {},
            ),
          ],
        ),
        _gap,
        Row(
          children: [
            BrutalCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Seats',
            ),
            _gap,
            BrutalCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Standing',
            ),
            _gap,
            BrutalSwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
            _gap,
            BrutalSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Off'),
          ],
        ),
        _gap,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, word) in const ['Music', 'Talks', 'Film'].indexed)
              BrutalChip(
                label: Text(word),
                selected: i == 1,
                onSelected: (_) {},
              ),
          ],
        ),
        _gap,
        BrutalSegmentedButton<int>(
          segments: const [
            BrutalSegment(value: 0, label: Text('List')),
            BrutalSegment(value: 1, label: Text('Grid')),
            BrutalSegment(value: 2, label: Text('Map')),
          ],
          value: 1,
          onChanged: (_) {},
          expand: false,
        ),
        _gap,
        BrutalToggleGroup<String>(
          options: const ['Day', 'Week', 'Month'],
          selected: const {'Week'},
          onSelectionChanged: (_) {},
          labelOf: (s) => s,
        ),
        _gap,
        const BrutalTextField(hintText: 'Search events'),
        _gap,
        Row(
          children: [
            BrutalStepper(
              value: 2,
              onChanged: (_) {},
              semanticLabel: 'Tickets',
            ),
            _gap,
            Expanded(
              child: BrutalSlider(
                value: 0.6,
                onChanged: (_) {},
                semanticLabel: 'Volume',
              ),
            ),
          ],
        ),
        _gap,
        BrutalListGroup(
          children: [
            BrutalListTile(title: const Text('Low Tide'), onTap: () {}),
            BrutalListTile(
              title: const Text('Field Notes'),
              selected: true,
              onTap: () {},
            ),
          ],
        ),
        _gap,
        const Row(
          children: [
            BrutalAvatar(name: 'Ada Park'),
            _gap,
            BrutalTag(Text('Few left')),
            _gap,
            Expanded(child: BrutalProgressBar(value: 0.4)),
          ],
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);

  for (final (name, make) in [
    ('own', (BrutalThemeData t) => t),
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
                ? BrutalThemeData.dark()
                : BrutalThemeData.light(),
          );
          await tester.pumpWidget(
            BrutalApp(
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
