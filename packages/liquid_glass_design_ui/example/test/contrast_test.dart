import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support/lots.dart';

// With Increase Contrast on, every word and icon of every part of the catalogue reads well. With it off the look keeps Apple's own greys
// and blues, some of which are fainter, as Apple's are.
//
// A widget test does not draw glass (its shader needs the engine's GPU), so words on glass are read against the page under it, which is
// not what anyone sees: those readings are left out here.
//
// With MORE=false it reads the page as it is by default and only writes the faintest readings to OUT, for the provenance file's list of
// Apple's own colours.
void main() {
  const only = String.fromEnvironment('COMBO'),
      more = bool.fromEnvironment('MORE', defaultValue: true);
  for (final width in [390.0, 1440.0]) {
    for (final dark in [false, true]) {
      final name = '${width.toInt()}${dark ? ' dark' : ' light'}';
      if (only.isNotEmpty && !only.split(',').contains(name)) continue;
      testWidgets('every part at $name${more ? ' with more contrast' : ''}', (
        t,
      ) async {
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
            builder: (context, _) => MediaQuery(
              data: MediaQuery.of(context).copyWith(highContrast: more),
              child: Catalogue(
                brightness: dark ? Brightness.dark : Brightness.light,
                photos: false,
                bar: false,
              ),
            ),
          ),
        );
        await t.pump(const Duration(seconds: 1));
        const check = DesignContrastCheck(
          label: 'Liquid Glass',
          failUnder: DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3),
          pixelRatio: 2,
        );
        final parts = catalogueParts();
        expect(parts, hasLength(greaterThan(60)));
        final problems = <String>{};
        // The words of a problem, without what is cut off at their end; null for one of another kind.
        String? wordsOf(String problem) =>
            RegExp(r'(?:words|a hint) "([^"]+)"')
                .firstMatch(problem)?[1]
                ?.replaceFirst(RegExp(r'…$'), '');
        Iterable<Element> under(String part) =>
            collectAllElementsFrom(parts[part]!, skipOffstage: true);
        Iterable<RenderParagraph> textIn(String part) =>
            under(part)
                .where((e) => e.widget is RichText)
                .map((e) => e.renderObject! as RenderParagraph);
        // Words over a glass face, and words drawn as a step from what lies under them, which the check reads as the step's own grey (the
        // tone test holds those with more contrast).
        Set<String> setAside(String part) {
          final faces = [
            for (final e in under(part))
              if (e.widget is Glass || e.widget is GlassGroup)
                if (e.renderObject case final RenderBox box when box.hasSize)
                  box.localToGlobal(Offset.zero) & box.size,
          ];
          return {
            for (final p in textIn(part))
              if (faces.any(
                    (f) =>
                        f.contains(p.localToGlobal(p.size.center(Offset.zero))),
                  ) ||
                  const [
                    BlendMode.difference,
                    BlendMode.plus,
                  ].contains(p.text.style?.foreground?.blendMode))
                p.text.toPlainText(),
          };
        }

        await lookAtLots(t, parts, size, (lot) async {
          final aside = {for (final part in lot.keys) part: setAside(part)};
          bool stands(String part, String problem) {
            final words = wordsOf(problem);
            return words == null ||
                !aside[part]!.any((w) => w.startsWith(words));
          }

          final found = await findIn(
            t,
            check,
            lot,
            // Those that have the words of a problem, and don't set them aside.
            asks: (part, all) => all.any((problem) {
              final words = wordsOf(problem);
              return words == null ||
                  stands(part, problem) &&
                      textIn(part).any(
                        (p) => p.text
                            .toPlainText(includeSemanticsLabels: false)
                            .contains(words),
                      );
            }),
          );
          problems.addAll([
            for (final MapEntry(key: part, value: all) in found.entries)
              for (final p in all)
                if (stands(part, p)) '$part: $p',
          ]);
        });
        const out = String.fromEnvironment('OUT');
        if (out.isNotEmpty) {
          File(out).writeAsStringSync(
            '=== $name\n${problems.join('\n')}\n',
            mode: FileMode.append,
          );
        }
        if (more) expect(problems, isEmpty, reason: problems.join('\n'));
      }, timeout: const Timeout(Duration(minutes: 20)));
    }
  }
}
