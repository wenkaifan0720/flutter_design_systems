// Neumorphism's signature drawn: each face form under each place of the one light, by day and by night, left to right
// and right to left (the light's start mirrors), and the relief's distance, intensity and blur on a raised and a pressed
// face. Recorded on macOS with the goldens tag.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

const _stage = ValueKey('stage');

const _lights = <AlignmentGeometry>[
  AlignmentDirectional.topStart,
  Alignment.topCenter,
  AlignmentDirectional.topEnd,
  AlignmentDirectional.centerStart,
];

Widget _face(NeumorphicSurfaceLevel cast, NeumorphicReliefStyle? own) =>
    Padding(
      padding: const EdgeInsets.all(22),
      child: NeumorphicSurface(
        cast: cast,
        style: own?.asStyle(),
        child: const SizedBox(width: 72, height: 48),
      ),
    );

Future<void> _pump(
  WidgetTester tester,
  Widget Function(NeumorphicThemeData theme) build, {
  required bool dark,
  required TextDirection direction,
  required Size size,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    neumorphicApp(
      Builder(
        builder: (context) {
          final theme = NeumorphicTheme.of(context);
          return Align(
            alignment: AlignmentDirectional.topStart,
            child: RepaintBoundary(
              key: _stage,
              child: ColoredBox(
                color: theme.colors.background,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: build(theme),
                ),
              ),
            ),
          );
        },
      ),
      dark: dark,
      direction: direction,
      width: size.width,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final dark in [false, true]) {
    final time = dark ? 'night' : 'day';
    for (final direction in TextDirection.values) {
      testWidgets(
        'relief forms under each light, $time, ${direction.name}',
        (tester) async {
          await _pump(
            tester,
            (theme) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final form in NeumorphicForm.values)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final light in _lights)
                        NeumorphicTheme(
                          data: theme.copyWith(
                            relief: theme.relief.copyWith(light: light),
                          ),
                          child: _face(
                            NeumorphicSurfaceLevel.part,
                            NeumorphicReliefStyle(form: form),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            dark: dark,
            direction: direction,
            size: const Size(500, 400),
          );
          await expectLater(
            find.byKey(_stage),
            matchesGoldenFile(
              'goldens/relief/forms_${time}_${direction.name}.png',
            ),
          );
        },
        tags: ['goldens'],
        skip: !_recorded,
      );
    }

    testWidgets(
      'relief distance, intensity and blur, $time',
      (tester) async {
        const knobs = <NeumorphicReliefStyle>[
          NeumorphicReliefStyle(distance: .5),
          NeumorphicReliefStyle(),
          NeumorphicReliefStyle(distance: 1.6),
          NeumorphicReliefStyle(intensity: .5),
          NeumorphicReliefStyle(intensity: 1.6),
          NeumorphicReliefStyle(blur: .5),
          NeumorphicReliefStyle(blur: 2),
        ];
        await _pump(
          tester,
          (theme) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final cast in [
                NeumorphicSurfaceLevel.part,
                NeumorphicSurfaceLevel.well,
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final knob in knobs)
                      NeumorphicTheme(
                        data: theme.copyWith(relief: theme.relief.merge(knob)),
                        child: _face(cast, null),
                      ),
                  ],
                ),
            ],
          ),
          dark: dark,
          direction: TextDirection.ltr,
          size: const Size(860, 260),
        );
        await expectLater(
          find.byKey(_stage),
          matchesGoldenFile('goldens/relief/knobs_$time.png'),
        );
      },
      tags: ['goldens'],
      skip: !_recorded,
    );
  }
}
