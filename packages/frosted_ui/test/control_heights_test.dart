// One height scale for the controls (FrostedControlHeights: 32, 44 and 48
// at standard density), the density moving every step 4 a step: a button, an
// icon button, a text field, a select, a date field, the segmented strip
// (filled or not) and a menu's row stand at the medium step, a small button,
// a small icon button and a chip at the small one, a wide button at the
// large one. A row never stands under the touch target (40).
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void _drop(Object? _) {}

double _outerGlass(WidgetTester t, String key) => t
    .getSize(
      find
          .descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(FrostedGlass),
          )
          .first,
    )
    .height;

Future<Map<String, double>> _heights(
  WidgetTester t,
  FrostedThemeData theme,
) async {
  t.view.physicalSize = const Size(1440, 1800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  Widget k(String key, Widget w) => KeyedSubtree(
    key: ValueKey(key),
    child: Align(alignment: AlignmentDirectional.centerStart, child: w),
  );
  const segments = [
    FrostedButtonSegment(1, Text('Day')),
    FrostedButtonSegment(2, Text('Week')),
  ];
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (c, page) =>
          FrostedHost(theme: theme, darkTheme: theme, child: page!),
      home: SingleChildScrollView(
        child: SizedBox(
          width: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              k(
                'button',
                FrostedButton(onPressed: () {}, child: const Text('Save')),
              ),
              k(
                'glass button',
                FrostedButton.glass(
                  onPressed: () {},
                  child: const Text('Cancel'),
                ),
              ),
              k(
                'small button',
                FrostedButton.glass(
                  size: FrostedButtonSize.small,
                  onPressed: () {},
                  child: const Text('See all'),
                ),
              ),
              k(
                'wide button',
                FrostedButton(
                  expand: true,
                  onPressed: () {},
                  child: const Text('Review'),
                ),
              ),
              k(
                'icon button',
                FrostedIconButton(
                  const Icon(FrostedGlyphs.close),
                  semanticLabel: 'Close',
                  onPressed: () {},
                ),
              ),
              k(
                'small icon button',
                FrostedIconButton(
                  const Icon(FrostedGlyphs.close),
                  size: FrostedIconButtonSize.small,
                  semanticLabel: 'Close',
                  onPressed: () {},
                ),
              ),
              k(
                'text field',
                const FrostedTextField(labelText: 'Name', onChanged: _drop),
              ),
              k(
                'select',
                const FrostedSelect<int>(
                  labelText: 'Plan',
                  value: 1,
                  onChanged: _drop,
                  options: [FrostedSelectOption(1, Text('Starter'))],
                ),
              ),
              k(
                'date field',
                FrostedDateField(
                  labelText: 'Due',
                  value: DateTime(2026, 12, 10),
                  onChanged: _drop,
                ),
              ),
              k(
                'segmented',
                const FrostedSegmentedButton<int>(
                  label: 'Range',
                  value: 1,
                  onChanged: _drop,
                  segments: segments,
                ),
              ),
              k(
                'segmented, filled',
                const FrostedSegmentedButton<int>(
                  label: 'Range',
                  fill: true,
                  value: 1,
                  onChanged: _drop,
                  segments: segments,
                ),
              ),
              k('chip', FrostedChip(const Text('Coffee'), onPressed: () {})),
              k(
                'menu',
                const FrostedMenu<int>(
                  onSelected: _drop,
                  items: [FrostedMenuItem(1, Text('Copy'))],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return {
    for (final key in [
      'button',
      'glass button',
      'small button',
      'wide button',
      'icon button',
      'small icon button',
      'text field',
      'select',
      'date field',
      'segmented',
      'segmented, filled',
      'chip',
    ])
      key: _outerGlass(t, key),
    'menu row': t
        .getSize(
          find
              .ancestor(
                of: find.text('Copy'),
                matching: find.byType(ConstrainedBox),
              )
              .first,
        )
        .height,
  };
}

Map<String, double> _ladder(
  double small,
  double medium,
  double large, {
  double row = 40,
}) => {
  'button': medium,
  'glass button': medium,
  'small button': small,
  'wide button': large,
  'icon button': medium,
  'small icon button': small,
  'text field': medium,
  'select': medium,
  'date field': medium,
  'segmented': medium,
  'segmented, filled': medium,
  'chip': small,
  'menu row': medium < row ? row : medium,
};

void main() {
  final cases =
      <String, (FrostedThemeData, Map<String, double>, TargetPlatform?)>{
        'standard': (
          FrostedThemeData(density: FrostedDensity.standard),
          _ladder(32, 44, 48),
          null,
        ),
        'comfortable': (
          FrostedThemeData(density: FrostedDensity.comfortable),
          _ladder(28, 40, 44),
          null,
        ),
        // At the compact density a pointer's target is the face: every
        // medium control draws 36, the fields too.
        'compact (a desktop)': (
          FrostedThemeData(density: FrostedDensity.compact),
          _ladder(24, 36, 40, row: 0),
          TargetPlatform.macOS,
        ),
        // A finger's target stays 40: a text field's well never stands under
        // it (a band round it would merge the controls it holds into its
        // node); the pressable parts keep their faces in a 40 target.
        'compact (a phone)': (
          FrostedThemeData(density: FrostedDensity.compact),
          {..._ladder(24, 36, 40), 'text field': 40},
          TargetPlatform.android,
        ),
        "an app's own scale": (
          FrostedThemeData(
            density: FrostedDensity.standard,
            controlHeights: const FrostedControlHeights(
              small: 28,
              medium: 40,
              large: 52,
            ),
          ),
          _ladder(28, 40, 52),
          null,
        ),
      };
  for (final MapEntry(key: name, value: (theme, want, platform))
      in cases.entries) {
    testWidgets('every control stands on the scale at $name', (t) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        final got = await _heights(t, theme);
        for (final MapEntry(:key, :value) in want.entries) {
          expect(got[key], closeTo(value, .5), reason: '$key at $name');
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets(
    'at compact on a desktop a text field and a button share a top and a foot',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        await t.pumpWidget(
          FrostedApp(
            debugShowCheckedModeBanner: false,
            theme: FrostedThemeData(density: FrostedDensity.compact),
            home: FrostedScaffold(
              scroll: false,
              body: Center(
                child: SizedBox(
                  width: 420,
                  child: Row(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: FrostedTextField(
                          labelText: 'Find',
                          hintText: 'Search books',
                        ),
                      ),
                      FrostedButton(onPressed: () {}, child: const Text('Add')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final field = t.getRect(
          find
              .descendant(
                of: find.byType(FrostedTextField),
                matching: find.byType(FrostedGlass),
              )
              .first,
        );
        final button = t.getRect(
          find
              .descendant(
                of: find.byType(FrostedButton),
                matching: find.byType(FrostedGlass),
              )
              .first,
        );
        expect(field.height, 36);
        expect(field.top, closeTo(button.top, .01));
        expect(field.bottom, closeTo(button.bottom, .01));
        expect(
          FrostedThemeData(density: FrostedDensity.compact)
              .tapTargetsAtDensity
              .pointer,
          const Size.square(24),
        );
        expect(
          FrostedThemeData(density: FrostedDensity.compact)
              .tapTargetsAtDensity
              .touch,
          const Size.square(40),
        );
        expect(
          FrostedThemeData(density: FrostedDensity.standard)
              .tapTargetsAtDensity
              .pointer,
          const Size.square(40),
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  test('the scale moves 4 a density step and eases', () {
    const look = FrostedControlHeights.look;
    expect(
      look.atDensity(FrostedDensity.compact),
      const FrostedControlHeights(small: 24, medium: 36, large: 40),
    );
    expect(identical(look.atDensity(FrostedDensity.standard), look), isTrue);
    expect(
      FrostedControlHeights.lerp(
        look,
        const FrostedControlHeights(medium: 40),
        .5,
      ).medium,
      42,
    );
    expect(FrostedThemeData().controlHeights, look);
    expect(
      FrostedThemeData()
          .copyWith(controlHeights: const FrostedControlHeights(medium: 40))
          .controlHeights
          .medium,
      40,
    );
  });
}
