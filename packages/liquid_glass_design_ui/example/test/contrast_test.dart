import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';
import 'package:ui_core_test/ui_core_test.dart';

// With Increase Contrast on, every word and icon of every part of the catalogue reaches WCAG 2's AA levels: words 4.5:1, large or bold
// words and icons 3:1. With it off the look keeps Apple's own greys and blues, some of which are under those levels, as Apple's are.
//
// A widget test does not draw glass (its shader needs the engine's GPU), so words on glass are read against the page under it, which is
// not what anyone sees: those readings are left out here.
//
// With MORE=false it reads the page as it is by default and only writes the readings under those levels to OUT, for the provenance file's
// list of Apple's own colours.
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
        final parts = [
          for (final w
              in find
                  .byWidgetPredicate(
                    (w) => w.key is ValueKey<(String, String)>,
                    skipOffstage: false,
                  )
                  .evaluate()
                  .map((e) => e.widget))
            if ((w.key! as ValueKey<(String, String)>).value case (
              'part',
              final name,
            ))
              name,
        ];
        expect(parts, hasLength(greaterThan(60)));
        final problems = <String>{};
        for (final part in parts) {
          final at = find.byKey(ValueKey(('part', part)), skipOffstage: false);
          await Scrollable.ensureVisible(t.element(at), alignment: .5);
          await t.pump(const Duration(milliseconds: 600));
          // Words over a glass face, and words drawn as a step from what lies under them, which the check reads as the step's own grey (the
          // tone test holds those at 4.5:1 with more contrast).
          final faces = [
            for (final face in const [Glass, GlassGroup])
              for (final e
                  in find
                      .descendant(of: at, matching: find.byType(face))
                      .evaluate())
                if (e.renderObject case final RenderBox box when box.hasSize)
                  box.localToGlobal(Offset.zero) & box.size,
          ];
          final setAside = {
            for (final p
                in find
                    .descendant(of: at, matching: find.byType(RichText))
                    .evaluate()
                    .map((e) => e.renderObject! as RenderParagraph))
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
          bool aside(String problem) {
            final words = RegExp(r'(?:words|a hint) "([^"]+)"')
                .firstMatch(problem)?[1];
            if (words == null) return false;
            final start = words.endsWith('…')
                ? words.substring(0, words.length - 1)
                : words;
            return setAside.any((w) => w.startsWith(start));
          }

          final report = await check.checkOn(t, at: at);
          problems.addAll([
            for (final p in report.problems)
              if (!aside(p)) '$part: $p',
          ]);
        }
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
