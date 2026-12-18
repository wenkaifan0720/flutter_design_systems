import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart' show RenderCapCenter;
import 'package:stint_core/stint_core.dart';
import 'package:stint_studio/stint_studio.dart';

// The Done, Reminder and Reminder time rows read as one even list: each
// title and its control stand in the middle of their row, and the titles one
// pitch apart. A title is read by its capitals, as it is drawn centred on
// them: its baseline less half the cap height.
double _capMiddle(WidgetTester tester, Finder text, {double? factor}) {
  final line = tester.renderObject<RenderParagraph>(text);
  factor ??= capFactor(tester, text);
  final size = line.textScaler.scale(line.text.style!.fontSize!);
  final painter = TextPainter(
    text: line.text,
    textDirection: line.textDirection,
    textScaler: line.textScaler,
  )..layout(maxWidth: line.size.width);
  addTearDown(painter.dispose);
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  return line.localToGlobal(Offset.zero).dy + baseline - factor * size / 2;
}

// The cap height the RawCapCenter around [text] centres it by.
double capFactor(WidgetTester tester, Finder text) {
  RenderObject? node = tester.renderObject(text);
  while (node is! RenderCapCenter) {
    node = node!.parent;
  }
  return node.effectiveCapHeightFactor;
}

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets('reminder rows stand one pitch apart at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        StintStudio(
          launch: StintLaunch.fromUri(
            Uri.parse('https://stint.example/?page=detail'),
          ),
          repository: StintRepository(),
        ),
      );
      await tester.pumpAndSettle();
      const w = StintWords();
      await tester.ensureVisible(find.text(w.reminderTime).last);
      await tester.pumpAndSettle();

      Finder row(String title) => find
          .ancestor(
            of: find.text(title).last,
            matching: find.byType(StudioListTile),
          )
          .first;
      final titles = [w.done, w.reminder, w.reminderTime];
      final centres = [
        for (final t in titles) _capMiddle(tester, find.text(t).last),
      ];
      for (final (i, t) in titles.indexed) {
        expect(
          centres[i],
          closeTo(tester.getCenter(row(t)).dy, 0.5),
          reason: t,
        );
      }
      final controls = [
        find.descendant(of: row(w.done), matching: find.byType(StudioCheckbox)),
        find.descendant(
          of: row(w.reminder),
          matching: find.byType(StudioSwitch),
        ),
      ];
      for (final (i, c) in controls.indexed) {
        expect(
          tester.getCenter(c).dy,
          closeTo(centres[i], 0.5),
          reason: titles[i],
        );
      }
      // The time at the row's end stands on its title's capitals.
      final time = find.descendant(
        of: row(w.reminderTime),
        matching: find.text(w.clock(9 * 60 + 30)),
      );
      expect(
        _capMiddle(
          tester,
          time,
          factor: capFactor(tester, find.text(w.reminderTime).last),
        ),
        closeTo(centres[2], 0.5),
      );
      final pitch = centres[1] - centres[0];
      expect(centres[2] - centres[1], closeTo(pitch, 0.5), reason: '$centres');
      expect(pitch, lessThanOrEqualTo(tester.getSize(row(w.done)).height + 1));
    });
  }
}
