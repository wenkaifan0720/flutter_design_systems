// The numbers over a week's bars have one size, and so have the names of the
// days under them: where one has to shrink to its column, all of them do. On the
// Time page of every edition, on two phones, in every language, at the text's
// own size and at twice that.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

/// How large each of [texts] is drawn that shrinks to its room.
Map<String, double> _drawn(WidgetTester tester, Set<String> texts) => {
  for (final box in tester.renderObjectList<RenderParagraph>(
    find.descendant(
      of: find.byType(FittedBox),
      matching: find.byType(RichText),
    ),
  ))
    if (texts.contains(box.text.toPlainText()))
      box.text.toPlainText():
          box.textScaler.scale(box.text.style!.fontSize!) *
          box.getTransformTo(null).storage[0].abs(),
};

void main() {
  setUpAll(loadRoboto);
  for (final look in looks) {
    testWidgets("$look: the texts of a week's bars have one size", (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final problems = <String>[];
      for (final language in StintLanguage.values) {
        for (final (width, scale) in const [
          (360.0, 1.0),
          (402.0, 1.0),
          (360.0, 2.0),
        ]) {
          tester.view.physicalSize = Size(width, 1600);
          final app = await tester.runAsync(
            () => studies.openStudy(
              look,
              StintLaunch(place: Place.time, language: language, scale: scale),
            ),
          );
          await tester.pumpWidget(app!);
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
          final c = tester
              .widget<StudioScope>(find.byType(StudioScope).first)
              .host
              .currentState!
              .c;
          final w = c.words;
          for (final (texts, slack) in [
            (
              {
                for (final minutes in c.dailyMinutes(c.week))
                  if (minutes > 0) ...[
                    w.duration(minutes),
                    w.hours(minutes),
                    w.clock(minutes),
                  ],
              },
              1.03,
            ),
            // Today's name is bolder, so wider, and has to be a little smaller.
            ({for (var i = 0; i < 7; i++) w.weekday(addDays(c.week, i))}, 1.1),
          ]) {
            final sizes = _drawn(tester, texts);
            if (sizes.isEmpty) continue;
            final all = sizes.values.toList()..sort();
            if (all.last > all.first * slack) {
              problems.add(
                '${language.name}, ${width.round()} wide, text at '
                '${(scale * 100).round()} %: ${sizes.entries.map((it) => '"${it.key}" at ${it.value.toStringAsFixed(1)}').join(', ')}',
              );
            }
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
