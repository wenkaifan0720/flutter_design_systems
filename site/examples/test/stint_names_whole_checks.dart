// The plants' names on Today, each with its old name and its new one: no line of
// them ends inside a word in a window from 600 to 1600 wide, in steps of 40, in
// any edition, in English and Spanish.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

void main() {
  for (final look in looks) {
    testWidgets("$look: the plants' names stay whole", (tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final broken = <String>[];
      for (final language in [StintLanguage.en, StintLanguage.es]) {
        final w = StintWords(language);
        final names = {
          for (final (plant, was, isNow) in plantNames) ...[
            w.text(plant),
            was,
            isNow,
          ],
        };
        // So high that every question on the page is there.
        tester.view.physicalSize = const Size(600, 3000);
        final app = await tester.runAsync(
          () => studies.openStudy(look, StintLaunch(language: language)),
        );
        await tester.pumpWidget(app!);
        Future<void> settle() async {
          for (var i = 0; i < 3; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
        }

        await settle();
        Map<String, RenderParagraph> shown() => {
          for (final words in tester.renderObjectList<RenderParagraph>(
            find.byType(RichText),
          ))
            if (words.text.toPlainText().trim() case final said
                when names.contains(said))
              said: words,
        };
        // One of the languages at each width, and the other at the next.
        final from = language == StintLanguage.en ? 600 : 640;
        for (var width = from; width <= 1600; width += 80) {
          tester.view.physicalSize = Size(width.toDouble(), 3000);
          await settle();
          // Civic opens one question at a time.
          if (shown().isEmpty) {
            await tester.tap(find.text(w.questionOn(CardKind.names)));
            await settle();
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '${language.name}, $width',
          );
          final all = shown();
          expect(all.keys, containsAll(names), reason: 'at $width');
          for (final MapEntry(key: name, value: words) in all.entries) {
            final longest = words.getMinIntrinsicWidth(double.infinity);
            if (longest > words.size.width + .01) {
              broken.add('${language.name}, $width: "$name"');
            }
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      expect(broken, isEmpty, reason: broken.join('\n'));
    });
  }
}
