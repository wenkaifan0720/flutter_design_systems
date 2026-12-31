// Who is on a project stands on one line at every width, in every edition: as many
// faces as have room, all of one size, and "+2" for the rest, as a face of the same
// size whose words are their names. At a window of 1600 with the docs beside it the
// last two of eight stood alone in a second row.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

/// The looks whose own row of faces it is; the others say the names or none.
const own = {'ant': 'AntAvatarGroup', 'spectrum': 'SpectrumAvatarGroup'};
const without = {
  'carbon',
  'civic',
  'cyberdeck',
  'hyper',
  'liquid_glass',
  'nothing',
  'one_ui',
  'streamline',
};

void main() {
  final names = {
    for (final p in team) p.id: p.name.inLanguage(StintLanguage.en),
    for (final a in agents) a.id: a.name,
  };
  for (final look in looks) {
    testWidgets('$look: who is on a project stands on one line', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final launch = StintLaunch.fromUri(
        Uri.parse('https://stint.test/?page=projects'),
      );
      final settings = StintSettings(launch);
      final app = await tester.runAsync(
        () => studies.openStudy(look, launch.sharing(settings)),
      );
      tester.view.physicalSize = const Size(402, 2000);
      await tester.pumpWidget(app!);
      for (final (width, scale) in const [
        (402.0, 1.0),
        (402.0, 1.5),
        (640.0, 1.0),
        (1024.0, 1.0),
        (1230.0, 1.0),
        (1440.0, 1.0),
        (1440.0, 1.5),
      ]) {
        settings.update(() => settings.scale = scale);
        tester.view.physicalSize = Size(width, 2000);
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        final where = 'at $width, text at $scale';
        final lines = own[look] == null
            ? find.byType(TeamFaces)
            : find.byWidgetPredicate((w) => '${w.runtimeType}' == own[look]);
        final faces = find.byWidgetPredicate(
          (w) => '${w.runtimeType}' == '_Face',
        );
        // On a phone and in large text some say a project in a line without them.
        if (without.contains(look)) {
          expect(lines, findsNothing, reason: where);
        } else if (scale == 1 && width > 1200) {
          expect(lines, findsWidgets, reason: where);
        }
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Wrap &&
                w.children.length > 4 &&
                w.children.every((one) => '${one.runtimeType}' == '_Face'),
          ),
          findsNothing,
          reason: where,
        );
        // A card says how many they are; their names would be a long wait.
        if (own[look] != null || find.byType(TeamFaces).evaluate().isNotEmpty) {
          expect(
            find.semantics.byPredicate(
              (node) =>
                  node.label.contains('Field guide') &&
                  node.label.contains('5 people, 3 agents'),
            ),
            findsOne,
            reason: where,
          );
        }
        for (final line in lines.evaluate()) {
          final whole = find.byElementPredicate((e) => e == line);
          final room = tester.getRect(whole);
          final rects = [
            for (final face
                in find.descendant(of: whole, matching: faces).evaluate())
              tester.getRect(find.byElementPredicate((e) => e == face)),
          ];
          for (final rect in rects) {
            expect(rect.top, closeTo(rects.first.top, .6), reason: where);
            expect(rect.width, closeTo(rects.first.width, .6), reason: where);
            expect(rect.left, greaterThan(room.left - .6), reason: where);
            expect(rect.right, lessThan(room.right + .6), reason: where);
          }
          if (line.widget case TeamFaces(:final who)) {
            final rest = who.length - rects.length;
            if (rest == 0) continue;
            // One of them stands for the rest.
            expect(
              find.descendant(
                of: whole,
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Semantics &&
                      w.properties.label ==
                          [
                            for (final one in who.skip(rects.length - 1))
                              names[one],
                          ].join(', '),
                ),
              ),
              findsOne,
              reason: where,
            );
          }
        }
        tester.takeException();
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
