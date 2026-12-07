// One app style on every part, through the theme alone, as an app makes
// Clay its own (12-01): keys, fields, selectors and chips 40 high, choices 28
// (their targets stay 40), every face cornered 12 with a 2 px side, by day
// and by night at twice the pixels (goldens/app_style), beside Clay's own.
library;

import 'dart:convert';
import 'dart:io';

import 'package:clay_ui/clay_parts.dart' show clayRegisteredFamily;
import 'package:clay_ui/clay_ui.dart';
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
      family.startsWith('packages/') ? family : clayRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// The app's one style: 12 corners, a 2 px side, and a height where given.
ClayStyle _app(ClayColors c, {double? height}) => ClayStyle(
  shape: const WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  ),
  side: WidgetStatePropertyAll(BorderSide(color: c.textSecondary, width: 2)),
  fixedSize: height == null
      ? null
      : WidgetStatePropertyAll(Size.fromHeight(height)),
);

ClayThemeData _styled(ClayThemeData t) {
  final control = _app(t.colors, height: 40);
  final choice = _app(t.colors, height: 28);
  final face = _app(t.colors);
  return t.copyWith(
    buttonStyle: control,
    filledButtonStyle: control,
    iconButtonStyle: _app(t.colors)
        .copyWith(fixedSize: const WidgetStatePropertyAll(Size.square(40))),
    textFieldStyle: control,
    segmentedButtonStyle: control,
    numberFieldStyle: control,
    checkboxStyle: _app(t.colors)
        .copyWith(fixedSize: const WidgetStatePropertyAll(Size.square(28))),
    switchStyle: choice,
    chipStyle: control,
    toggleGroupStyle: control,
    sliderStyle: face,
    groupStyle: face,
    tagStyle: face,
    avatarStyle: face,
    progressStyle: face,
  );
}

const _gap = SizedBox(width: 12, height: 12);

Widget _board() => ClayScaffold(
  showNavigation: false,
  body: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ClayButton(onPressed: () {}, child: const Text('Later')),
            _gap,
            ClayButton.filled(onPressed: () {}, child: const Text('Start')),
            _gap,
            ClayIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              tooltip: 'More',
              onPressed: () {},
            ),
          ],
        ),
        _gap,
        Row(
          children: [
            ClayCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Walk'),
            _gap,
            ClayCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Read',
            ),
            _gap,
            ClaySwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
            _gap,
            ClaySwitch(value: false, onChanged: (_) {}, semanticLabel: 'Off'),
          ],
        ),
        _gap,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, word) in const [
              'Morning',
              'Noon',
              'Evening',
            ].indexed)
              ClayChip(label: Text(word), selected: i == 1, onSelected: (_) {}),
          ],
        ),
        _gap,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ClaySegmentedButton<int>(
            segments: const [
              ClaySegment(value: 0, label: Text('Day')),
              ClaySegment(value: 1, label: Text('Week')),
              ClaySegment(value: 2, label: Text('Month')),
            ],
            selected: 1,
            onChanged: (_) {},
          ),
        ),
        _gap,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ClayToggleGroup<String>(
            toggles: const [
              ClayToggle(value: 'b', label: Text('Bold')),
              ClayToggle(value: 'i', label: Text('Italic')),
              ClayToggle(value: 'u', label: Text('Underline')),
            ],
            selected: const {'i'},
            onSelectionChanged: (_) {},
          ),
        ),
        _gap,
        const ClayTextField(hintText: 'Search habits'),
        _gap,
        Row(
          children: [
            ClayNumberField(
              value: 2,
              onChanged: (_) {},
              semanticLabel: 'Times a day',
            ),
            _gap,
            Expanded(
              child: ClaySlider(
                value: 0.6,
                onChanged: (_) {},
                semanticLabel: 'Goal',
              ),
            ),
          ],
        ),
        _gap,
        ClayGroup(
          children: [
            ClayListTile(title: const Text('Morning walk'), onTap: () {}),
            ClayListTile(
              title: const Text('Read twenty pages'),
              selected: true,
              onTap: () {},
            ),
          ],
        ),
        _gap,
        const Row(
          children: [
            ClayAvatar(name: 'Ada Park'),
            _gap,
            ClayTag(Text('Streak 12')),
            _gap,
            Expanded(child: ClayProgressBar(value: 0.4)),
          ],
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);

  for (final (name, make) in [
    ('own', (ClayThemeData t) => t),
    ('app', _styled),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$name style by ${brightness.name} matches its golden',
        (tester) async {
          tester.view.physicalSize = const Size(780, 1700);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme = make(
            brightness == Brightness.dark
                ? ClayThemeData.dark()
                : ClayThemeData.light(),
          );
          await tester.pumpWidget(
            ClayApp(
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
