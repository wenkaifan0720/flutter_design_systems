// A Settings page's labels start at their controls' edge: on a page with no
// text field each ClayFormField takes inset: false, as the README's palette
// picker does. With the default inset (the text fields' line, 16 in) the
// labels of an adopter's Settings stood 16 px in from the segmented button,
// the radio cups and the slider under them. Measured at native size, at 390
// and 1440, left to right and right to left; the README says so.
import 'dart:io';

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

enum _Look { light, dark }

void main() {
  test("the README tells a page with no text field to start each label at its "
      "control's edge, as the example's Settings does", () {
    final readme = File('README.md').readAsStringSync();
    expect(readme, contains('On a page with no text field'));
    expect(readme, contains('`inset: false`'));
    final example = File('example/lib/main.dart').readAsStringSync();
    final settings = RegExp(r'class SettingsPage [\s\S]*?\n}\n')
        .firstMatch(example)!
        .group(0)!;
    // Appearance, Colour, Text size and the yearly goal.
    expect('inset: false'.allMatches(settings), hasLength(4));
  });

  for (final width in [390.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'at ${width.round()} (${direction.name}) each label starts at '
        "its control's edge",
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 900);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, app) => ClayTheme(
                data: ClayThemeData.clay(Brightness.light),
                child: Directionality(textDirection: direction, child: app!),
              ),
              home: ClayScreen(
                maxWidth: ClayMetrics.readingWidth,
                topBar: const ClayTopBar(title: Text('Settings')),
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ClaySpacing.large,
                  children: [
                    ClayFormField(
                      labelText: 'Appearance',
                      inset: false,
                      child: ClaySegmentedButton<_Look>(
                        segments: const [
                          ClaySegment(value: _Look.light, label: Text('Light')),
                          ClaySegment(value: _Look.dark, label: Text('Dark')),
                        ],
                        selected: _Look.light,
                        onChanged: (_) {},
                      ),
                    ),
                    ClayFormField(
                      labelText: 'Colour',
                      inset: false,
                      mergeSemantics: false,
                      child: ClayRadioGroup<RawNamedPalette>(
                        options: [for (final p in clayPalettes) p.named],
                        groupValue: ClayThemeData.defaultPalette,
                        labelOf: (p) => p.label,
                        onChanged: (_) {},
                      ),
                    ),
                    ClayFormField(
                      labelText: 'Yearly goal',
                      inset: false,
                      helperText: '24 books this year',
                      child: ClaySlider(
                        value: 24,
                        min: 1,
                        max: 52,
                        onChanged: (_) {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final rtl = direction == TextDirection.rtl;
          double start(Rect r) => rtl ? r.right : r.left;
          for (final (label, control) in [
            ('Appearance', find.byType(ClaySegmentedButton<_Look>)),
            ('Colour', find.byType(ClayRadioGroup<RawNamedPalette>)),
            ('Yearly goal', find.byType(ClaySlider)),
            ('24 books this year', find.byType(ClaySlider)),
          ]) {
            final words = tester.getRect(find.text(label));
            final edge = tester.getRect(control);
            expect(
              start(words),
              moreOrLessEquals(start(edge), epsilon: 0.5),
              reason:
                  '"$label" starts at ${start(words)}, its control at '
                  '${start(edge)}',
            );
          }
        },
      );
    }
  }
}
