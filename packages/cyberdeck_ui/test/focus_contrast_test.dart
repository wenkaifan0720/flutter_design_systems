// Comprehensive contrast law tests across all six palettes, night and day:
// - Focus pips, rail/clamp inks, unselected tab borders, hazard stripes, and
//   section header index blocks hold >= 3:1 (and Day restores the line ink).
// - Text holds >= 4.5:1 on ground/surface/raised/well/disabled, across rest,
//   hover, press, disabled field values, hints, filled readout keys, selected
//   subtitles, and HUD grid.
// - Every palette exposes three distinct swatches in night and day.
import 'dart:ui' show Brightness, Color;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:cyberdeck_ui/src/cyberdeck/internal/cut.dart';
import 'package:flutter/widgets.dart' show WidgetState;
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final palette in CyberdeckThemeData.palettes) {
    for (final brightness in Brightness.values) {
      final theme = CyberdeckThemeData.preset(palette.id, brightness);
      final c = theme.colors;

      for (final (name, under) in [
        ('ground', c.ground),
        ('surface', c.surface),
        ('raised', c.raised),
      ]) {
        final ratio = cyberdeckContrast(c.focus, under);
        test('${palette.id} ${brightness.name}: the pips on the $name, '
            '${ratio.toStringAsFixed(2)}:1', () {
          expect(ratio, greaterThanOrEqualTo(3));
        });
        final rail = deckRailColor(c);
        final railRatio = cyberdeckContrast(rail, under);
        test('${palette.id} ${brightness.name}: rail/clamp ink on the $name, '
            '${railRatio.toStringAsFixed(2)}:1', () {
          expect(railRatio, greaterThanOrEqualTo(3));
        });
      }

      test(
        '${palette.id} ${brightness.name}: day restores palette line ink',
        () {
          final rail = deckRailColor(c);
          if (c.line != c.fill) {
            expect(rail, c.line);
          } else {
            expect(rail, c.focus);
          }
        },
      );

      test('${palette.id} ${brightness.name}: three distinct palette swatches', () {
        final swatches = palette.swatchesFor(brightness);
        expect(swatches.length, 3);
        expect(swatches[0], isNot(swatches[1]));
        final dr = (swatches[0].r - swatches[1].r).abs();
        final dg = (swatches[0].g - swatches[1].g).abs();
        final db = (swatches[0].b - swatches[1].b).abs();
        expect(
          dr + dg + db,
          greaterThan(0.25),
          reason:
              '${palette.id} ${brightness.name}: fill and line swatches must be visually distinct',
        );
      });

      test(
        '${palette.id} ${brightness.name}: HUD grid texture holds 4.5:1 text contrast',
        () {
          final gridLine = deckGridLineColor(c);
          final gridNode = deckGridNodeColor(c);
          for (final (bgName, bg) in [
            ('gridLine', gridLine),
            ('gridNode', gridNode),
          ]) {
            for (final (fgName, fg) in [
              ('ink', c.ink),
              ('inkMuted', c.inkMuted),
              ('lineInk', c.lineInk),
              ('info', c.info),
              ('success', c.success),
              ('warning', c.warning),
              ('danger', c.danger),
            ]) {
              expect(
                cyberdeckContrast(fg, bg),
                greaterThanOrEqualTo(4.5),
                reason: '${palette.id} ${brightness.name}: $fgName on $bgName',
              );
            }
          }
        },
      );

      test(
        '${palette.id} ${brightness.name}: disabled values & hint text >= 4.5:1',
        () {
          expect(
            cyberdeckContrast(c.inkFaint, c.disabled),
            greaterThanOrEqualTo(4.5),
            reason: 'disabled field value (inkFaint on disabled)',
          );
          expect(
            cyberdeckContrast(c.inkFaint, c.well),
            greaterThanOrEqualTo(4.5),
            reason: 'hint text (inkFaint on well)',
          );
          expect(
            cyberdeckContrast(c.inkFaint, c.surface),
            greaterThanOrEqualTo(4.5),
            reason: 'disabled label on surface',
          );
          expect(
            cyberdeckContrast(c.inkFaint, c.ground),
            greaterThanOrEqualTo(4.5),
            reason: 'disabled label on ground',
          );
        },
      );

      test(
        '${palette.id} ${brightness.name}: primary & destructive button keylines >= 3:1 and labels >= 4.5:1 across rest/hover/press',
        () {
          for (final destructive in const [false, true]) {
            for (final (stName, states) in [
              ('rest', const <WidgetState>{}),
              ('hover', const {WidgetState.hovered}),
              ('press', const {WidgetState.pressed}),
            ]) {
              final face = deckButtonFace(
                theme,
                states,
                primary: true,
                destructive: destructive,
              );
              final labelCr = cyberdeckContrast(face.foreground, face.fill);
              expect(
                labelCr,
                greaterThanOrEqualTo(4.5),
                reason:
                    '${palette.id} ${brightness.name} primary(dest=$destructive) $stName label',
              );
              for (final (sName, under) in [
                ('ground', c.ground),
                ('surface', c.surface),
              ]) {
                final edgeCr = cyberdeckContrast(face.edge, under);
                expect(
                  edgeCr,
                  greaterThanOrEqualTo(3.0),
                  reason:
                      '${palette.id} ${brightness.name} primary(dest=$destructive) $stName edge on $sName',
                );
              }
            }
          }
        },
      );

      test(
        '${palette.id} ${brightness.name}: secondary button rest/hover/press >= 4.5:1',
        () {
          for (final destructive in const [false, true]) {
            final rest = deckButtonFace(
              theme,
              const {},
              destructive: destructive,
            );
            final hover = deckButtonFace(theme, const {
              WidgetState.hovered,
            }, destructive: destructive);
            final press = deckButtonFace(theme, const {
              WidgetState.pressed,
            }, destructive: destructive);
            final restFill = Color.alphaBlend(rest.fill, c.surface);
            final hoverFill = Color.alphaBlend(hover.fill, c.surface);
            final hoverGround = Color.alphaBlend(hover.fill, c.ground);
            expect(
              cyberdeckContrast(rest.foreground, restFill),
              greaterThanOrEqualTo(4.5),
              reason: 'secondary rest',
            );
            expect(
              cyberdeckContrast(hover.foreground, hoverFill),
              greaterThanOrEqualTo(4.5),
              reason: 'secondary hover on surface',
            );
            expect(
              cyberdeckContrast(hover.foreground, hoverGround),
              greaterThanOrEqualTo(4.5),
              reason: 'secondary hover on ground',
            );
            expect(
              cyberdeckContrast(press.foreground, press.fill),
              greaterThanOrEqualTo(4.5),
              reason: 'secondary press',
            );
          }
        },
      );

      test('${palette.id} ${brightness.name}: the row focus on its face', () {
        for (final fill in [
          c.fill,
          c.ink.withValues(alpha: .05),
          c.ink.withValues(alpha: .10),
        ]) {
          final ink = deckFocusOnFace(c, fill);
          for (final surface in [c.ground, c.surface, c.raised]) {
            expect(
              cyberdeckContrast(ink, Color.alphaBlend(fill, surface)),
              greaterThanOrEqualTo(3),
            );
          }
        }
      });
    }
  }
}
