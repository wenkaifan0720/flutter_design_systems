// One app style on every part, through the theme alone, as an app makes
// Minimal its own (12-01): keys, fields and selectors 40 high, choices 28
// (their targets stay 40), every face cornered 12 with a 2 px side, by day
// and by night at twice the pixels (goldens/app_style), beside Minimal's
// own. The toggle group has no theme slot yet: it takes the same style on
// its own `style`. Recording also writes where the parts with nested fills
// stand (rects_<style>_<brightness>.json), for the sheet's corner zooms.
@Tags(['goldens'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'manifest_fonts.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

WidgetStatePropertyAll<T> _all<T>(T value) => WidgetStatePropertyAll<T>(value);

/// The app's one style: 12 corners, a 2 px side, and a size where given.
MinimalStyle _app(MinimalThemeData t, {Size? size}) => MinimalStyle(
  borderRadius: _all(const BorderRadius.all(Radius.circular(12))),
  side: _all(BorderSide(color: t.mutedForeground, width: 2)),
  fixedSize: size == null ? null : _all(size),
);

MinimalStyle _control(MinimalThemeData t) =>
    _app(t, size: const Size.fromHeight(40));

MinimalThemeData _styled(MinimalThemeData t) {
  final control = _control(t);
  final face = _app(t);
  return t.copyWith(
    components: t.components.copyWith(
      primaryButton: control,
      secondaryButton: control,
      ghostButton: control,
      iconButton: _app(t, size: const Size.square(40)),
      textField: control,
      segmentedButton: control,
      chip: _app(t, size: const Size.fromHeight(28)),
      checkbox: _app(t, size: const Size.square(28)),
      radio: _app(t, size: const Size.square(28)),
      switchTheme: _app(t, size: const Size(48, 28)),
      avatar: _app(t, size: const Size.square(40)),
      slider: face,
      card: face,
      listSection: face,
      badge: face,
    ),
  );
}

const _gap = SizedBox(width: 12, height: 12);

void _noop(Object? _) {}

Widget _board(MinimalStyle? toggles) => Builder(
  builder: (context) => ColoredBox(
    color: context.minimalTheme.background,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MinimalButton(onPressed: () {}, child: const Text('Save')),
              _gap,
              MinimalButton(
                variant: MinimalButtonVariant.secondary,
                onPressed: () {},
                child: const Text('Cancel'),
              ),
              _gap,
              MinimalIconButton(
                const MinimalGlyph(RawGlyph.close),
                semanticLabel: 'Close',
                onPressed: () {},
              ),
            ],
          ),
          _gap,
          const Row(
            children: [
              MinimalCheckbox(value: true, onChanged: _noop),
              _gap,
              MinimalCheckbox(value: false, onChanged: _noop),
              _gap,
              MinimalSwitch(
                key: ValueKey('switch-on'),
                value: true,
                onChanged: _noop,
                label: Text('Sync'),
              ),
              _gap,
              MinimalSwitch(
                value: false,
                onChanged: _noop,
                label: Text('Quiet'),
              ),
              _gap,
              MinimalAvatar('Ada Lovelace'),
              _gap,
              MinimalBadge(count: 3),
            ],
          ),
          _gap,
          const MinimalRadioGroup<int>(
            options: [
              MinimalRadioOption(value: 0, label: Text('Daily')),
              MinimalRadioOption(value: 1, label: Text('Weekly')),
            ],
            value: 0,
            onChanged: _noop,
            direction: Axis.horizontal,
          ),
          _gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, word) in const ['Open', 'Mine', 'Done'].indexed)
                MinimalChip(Text(word), selected: i == 1, onPressed: () {}),
            ],
          ),
          _gap,
          const MinimalSegmentedButton<int>(
            segments: [
              MinimalButtonSegment(0, Text('List')),
              MinimalButtonSegment(1, Text('Board')),
              MinimalButtonSegment(2, Text('Calendar')),
            ],
            value: 0,
            onChanged: _noop,
          ),
          _gap,
          Row(
            children: [
              MinimalToggleGroup<int>(
                items: const [
                  MinimalToggleItem(0, label: Text('Bold')),
                  MinimalToggleItem(1, label: Text('Italic')),
                ],
                selected: const {0},
                onSelectionChanged: _noop,
                style: toggles,
              ),
              _gap,
              MinimalButtonGroup(
                items: [
                  MinimalButtonGroupItem(
                    label: const Text('Prev'),
                    onPressed: () {},
                  ),
                  MinimalButtonGroupItem(
                    label: const Text('Next'),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
          _gap,
          const MinimalInputGroup(
            hintText: 'example.com',
            prefixText: 'https://',
          ),
          _gap,
          const MinimalSlider(value: .6, onChanged: _noop, showLabel: false),
          _gap,
          MinimalListSection(
            inset: true,
            children: [
              MinimalListTile(
                title: const Text('Inbox'),
                selected: true,
                onTap: () {},
              ),
              MinimalListTile(title: const Text('Archive'), onTap: () {}),
            ],
          ),
        ],
      ),
    ),
  ),
);

/// Where the parts with nested fills stand, in logical pixels.
Map<String, List<double>> _rects(WidgetTester tester) {
  List<double> of(Finder f) {
    final r = tester.getRect(f.first);
    return [r.left, r.top, r.width, r.height];
  }

  Finder face(Finder part) => find.descendant(
    of: part,
    matching: find.byWidgetPredicate(
      (w) => w is AnimatedContainer && w.decoration != null,
    ),
  );

  // The keys' faces are Minimal's own face box.
  Finder plate(Finder part) => find.descendant(
    of: part,
    matching: find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == 'MinimalAnimatedBox',
    ),
  );

  return {
    'button': of(plate(find.byType(MinimalButton))),
    'iconButton': of(plate(find.byType(MinimalIconButton))),
    'checkbox': of(face(find.byType(MinimalCheckbox))),
    'switch': of(face(find.byKey(const ValueKey('switch-on')))),
    'chip': of(find.byType(MinimalChip).at(1)),
    'segmented': of(find.byType(MinimalSegmentedButton<int>)),
    'toggleGroup': of(find.byType(MinimalToggleGroup<int>)),
    'buttonGroup': of(find.byType(MinimalButtonGroup)),
    'inputGroup': of(find.byType(MinimalInputGroup)),
    'listSection': of(find.byType(MinimalListSection)),
  };
}

void main() {
  setUpAll(loadManifestFonts);

  for (final (name, make) in [
    ('own', (MinimalThemeData t) => t),
    ('app', _styled),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('$name style by ${brightness.name} matches its golden', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(780, 1520);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final theme = make(MinimalThemeData.standard(brightness));
        await tester.pumpWidget(
          MinimalApp(
            debugShowCheckedModeBanner: false,
            light: brightness == Brightness.light ? theme : null,
            dark: brightness == Brightness.dark ? theme : null,
            brightness: brightness,
            home: Align(
              alignment: Alignment.topCenter,
              child: _board(name == 'app' ? _control(theme) : null),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MinimalApp),
          matchesGoldenFile('goldens/app_style/${name}_${brightness.name}.png'),
        );
        if (autoUpdateGoldenFiles) {
          File('test/goldens/app_style/rects_${name}_${brightness.name}.json')
              .writeAsStringSync(jsonEncode(_rects(tester)));
        }
      }, skip: !_recorded);
    }
  }
}
