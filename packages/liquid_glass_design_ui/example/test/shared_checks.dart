import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support/lots.dart';

// ui_core's shared checks on every part of the catalogue, on a phone (for a finger) and a desktop (for a pointer), light and dark, left
// to right and right to left, at 100 % and 200 % text. The parts are checked on the plain page: the checks that read pixels can't tell a glass
// part's rim from a photograph under it.

// What a check finds that is not a fault, and why.
bool _allowed(String part, String problem, {required bool rtl}) =>
    switch (part) {
      // The wheels' far rows lean away in perspective: the clip check reads the squeezed glyphs as cut by less than a pixel at the wheel's edge.
      'Date wheels' => RegExp(
        r'are cut at their (left|right) by 0\.\d px',
      ).hasMatch(problem),
      // At the accessibility sizes a place's name goes on to more lines, and a single word longer than the row breaks within itself, as Apple's
      // iPad sidebar does ("Flagg" over "ed").
      'Sidebar, list and page' =>
        problem.contains('is broken across two lines') &&
            problem.contains('Photographs'),
      // A badge's figures, 12 points of white on red, read to the pixel check as the test font's solid boxes; the test asserts their family.
      'Badge' =>
        problem.contains("draw their text in the test's own font") ||
            problem.contains("draws its text in the test's own font"),
      // Right to left, a line that wraps keeps the space it broke at hanging past its end, as text does; the clip check counts that space
      // (6.1 px of a 13-point line at 200 %) as words cut.
      'Stat' => rtl && problem.contains('are cut at their right by 6.1 px'),
      // A closed folder's picture before its name and its chevron after it read to the face check as a box drawn round the name, whose
      // foot is the picture's; nothing is drawn round it. Without the pictures the check passes.
      'Tree' => RegExp(
        r'a button "(Coast|Hills|Photos)": the ink of "\1" is [\d.]+ px from the foot of its face',
      ).hasMatch(problem),
      _ => false,
    };

// The checks at one width, light or dark. Each pair has a file of its own, as all of them in one take ten minutes on GitHub.
void testEveryPart({required double width, required bool dark}) {
  const only = String.fromEnvironment('COMBO');
  for (final rtl in [false, true]) {
    for (final big in [false, true]) {
      final name =
          '${width.toInt()}${dark ? ' dark' : ' light'}${rtl ? ' rtl' : ''}${big ? ' 200' : ''}';
      if (only.isNotEmpty && !only.split(',').contains(name)) continue;
      testWidgets('every part at $name', (t) async {
        final semantics = t.ensureSemantics();
        final size = Size(width, width < 800 ? 844 : 900);
        t.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.runAsync(() async {
          await loadGlass();
          await (FontLoader('Plex')
                ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
                ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
              .load();
          await (FontLoader(
            'Plex Mono',
          )..addFont(rootBundle.load('assets/IBMPlexMono-400.ttf'))).load();
        });
        await t.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF0088FF),
            builder: (context, _) => const Catalogue(
              brightness: Brightness.light,
              photos: false,
              bar: false,
            ),
          ),
        );
        await t.pump(const Duration(seconds: 1));
        for (final (flip, on) in [
          ('Dark', dark),
          ('Right to left', rtl),
          ('Text 200 %', big),
        ]) {
          if (!on) continue;
          // On a right-to-left page the gallery marks its English words left to right.
          final label = find.byWidgetPredicate(
            (w) => w is Text && w.data?.replaceAll('\u200E', '') == flip,
          );
          final row = find
              .ancestor(of: label.first, matching: find.byType(Row))
              .first;
          await t.tap(
            find.descendant(of: row, matching: find.byType(GlassSwitch)).first,
          );
          await t.pump(const Duration(seconds: 1));
        }
        final checks = <DesignCheck>[
          DesignTapTargetCheck(
            label: 'Liquid Glass',
            input: width < 800 ? RawInput.touch : RawInput.pointer,
          ),
          const DesignOverflowCheck(label: 'Liquid Glass'),
          const DesignWordBreakCheck(label: 'Liquid Glass'),
          const DesignClipCheck(label: 'Liquid Glass'),
          const DesignFaceInsetCheck(
            label: 'Liquid Glass',
            faces: {Glass, GlassGroup},
            pixelRatio: 2,
          ),
        ];
        final parts = catalogueParts();
        expect(parts, hasLength(greaterThan(60)));
        final problems = <String>{};
        await lookAtLots(t, parts, size, (lot) async {
          for (final check in checks) {
            final found = await findIn(t, check, lot);
            problems.addAll([
              for (final MapEntry(key: part, value: all) in found.entries)
                for (final p in all)
                  if (!_allowed(part, p, rtl: rtl)) '$part: $p',
            ]);
          }
        });
        const out = String.fromEnvironment('OUT');
        if (out.isNotEmpty) {
          File(out).writeAsStringSync(
            '=== $name\n${problems.join('\n')}\n',
            mode: FileMode.append,
          );
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
        // A badge's figures are in the app's own font, though at 12 points, white on red, the face check reads them as dense as the
        // test font's boxes (an allowance below).
        for (final words in const ['3', 'New']) {
          for (final text in t.widgetList<Text>(
            find.descendant(
              of: find.byKey(
                const ValueKey(('part', 'Badge')),
                skipOffstage: false,
              ),
              matching: find.text(words),
              skipOffstage: false,
            ),
          )) {
            expect(
              text.style?.fontFamily ??
                  DefaultTextStyle.of(t.element(find.byWidget(text)))
                      .style
                      .fontFamily,
              anyOf(isNull, 'Plex'),
            );
          }
        }
        semantics.dispose();
      }, timeout: const Timeout(Duration(minutes: 20)));
    }
  }
}
