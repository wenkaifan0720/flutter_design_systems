import 'package:appliance_ui/appliance_ui.dart'
    show
        ApplianceButton,
        ApplianceCombobox,
        ApplianceLamp,
        ApplianceSelect,
        ApplianceSurface,
        applianceLoadFonts;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_appliance/stint_appliance.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart' show StudioScope, TeamFaces;
import 'package:ui_core/ui_core.dart' show RawButton;

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/entries.dart';
import '../../stint_core/test/support/screen.dart';

// What is Appliance's own on the pages: the running task on one display, the
// plan and the week on slips that add up, a dial for each project, and the
// styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintAppliance(launch: launch, repository: repository),
    loadFonts: applianceLoadFonts,
  );

  checkEnds(studio, design: 'appliance_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkTimeKeys(studio, ApplianceButton);

  // On a computer the project ended 45 before the day over it.
  testWidgets('the fields of a dialog are as wide as each other', (
    tester,
  ) async {
    await studio.open(tester, 'page=time', width: 1280);
    // ignore: unawaited_futures
    tester
        .widget<StudioScope>(find.byType(StudioScope).first)
        .host
        .currentState!
        .addTime();
    await settle(tester);
    final select = tester.getRect(
      find.byWidgetPredicate((widget) => widget is ApplianceSelect).last,
    );
    final box = tester.getRect(
      find
          .descendant(
            of: find.byWidgetPredicate((widget) => widget is ApplianceSelect),
            matching: find.byType(RawButton),
          )
          .last,
    );
    expect(box.width, moreOrLessEquals(select.width, epsilon: 3));
    final note = tester.getRect(find.byType(EditableText).last);
    expect(box.right, greaterThan(note.right));
  });

  // In a tablet's window and beside the list the stage and the estimate ended
  // before the fields between them.
  testWidgets("a task's fields are as wide as each other", (tester) async {
    for (final width in [700.0, 1440.0]) {
      await studio.open(
        tester,
        'page=detail&layout=list',
        width: width,
        height: 1400,
      );
      final edges = {
        for (final field
            in find
                .byWidgetPredicate(
                  (widget) =>
                      widget is ApplianceSelect || widget is ApplianceCombobox,
                )
                .evaluate())
          for (final box
              in find
                  .descendant(
                    of: find.byWidget(field.widget),
                    matching: find.byType(ApplianceSurface),
                  )
                  .evaluate()
                  .take(1))
            (box.renderObject! as RenderBox).size.width.round(),
      };
      expect(edges, hasLength(lessThan(2)), reason: 'at $width: $edges');
    }
  });

  // With large text the lamp stood between the two lines of the name.
  testWidgets('the lamp of the running task is on its first line', (
    tester,
  ) async {
    await studio.open(tester, 'page=today&scale=2', width: 402, height: 1400);
    final name = find.text('Proof the studio map').first;
    final words = tester.renderObject<RenderParagraph>(
      find.descendant(of: name, matching: find.byType(RichText)),
    );
    final lines = words.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 20),
    );
    expect(lines.map((line) => line.top.round()).toSet(), hasLength(2));
    final first = words.localToGlobal(lines.first.toRect().center);
    final lamp = tester.getCenter(
      find
          .descendant(
            of: find.ancestor(of: name, matching: find.byType(Row)).first,
            matching: find.byType(ApplianceLamp),
          )
          .first,
    );
    expect(lamp.dy, moreOrLessEquals(first.dy, epsilon: 3));
  });

  testWidgets(
    'one display shows the running task, on every page of a desktop',
    (tester) async {
      for (final page in ['today', 'tasks', 'time', 'projects', 'settings']) {
        await studio.open(tester, 'page=$page', width: 1440);
        expect(find.text('01:42:00'), findsOne, reason: page);
      }
      // A phone has it on Today alone.
      await studio.open(tester, 'page=today', width: 402);
      expect(find.text('01:42:00'), findsOne);
      await studio.open(tester, 'page=tasks', width: 402);
      expect(find.text('01:42:00'), findsNothing);
    },
  );

  testWidgets('a slip adds up what stands on it', (tester) async {
    int minutes(String text) {
      final parts = RegExp(r'^(?:(\d+)h)?\s?(?:(\d+)m)?$').firstMatch(text)!;
      return int.parse(parts[1] ?? '0') * 60 + int.parse(parts[2] ?? '0');
    }

    final figure = RegExp(r'^(\d+h( \d+m)?|\d+m)$');
    List<int> under(WidgetTester tester, Finder head) {
      final slip = tester.getRect(
        find.ancestor(of: head, matching: find.byType(PhysicalShape)).first,
      );
      return [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final said?
              when figure.hasMatch(said) &&
                  slip.contains(tester.getCenter(find.byWidget(e.widget))))
            minutes(said),
      ];
    }

    for (final width in [402.0, 1440.0]) {
      // The plan, then its total.
      await studio.open(tester, 'page=today', width: width, height: 2400);
      final plan = under(tester, find.text(w.todaysPlan));
      expect(plan, hasLength(5), reason: 'at $width');
      expect(plan.take(4).reduce((a, b) => a + b), plan.last);
      // Every day before its entries, and the week at the foot. A phone has the
      // older days folded away.
      if (width < 600) continue;
      await studio.open(tester, 'page=time', width: width, height: 2400);
      final week = under(tester, find.text('Maya Reed').last);
      final total = week.last, lines = week.sublist(0, week.length - 1);
      expect(lines.reduce((a, b) => a + b), 2 * total);
    }
  });

  // The last of eight stood alone on a second line, beside the day.
  testWidgets('who is on a project stands on one line, over the day', (
    tester,
  ) async {
    for (final width in [640.0, 740.0, 834.0, 1024.0, 1366.0, 1440.0, 1920.0]) {
      await studio.open(tester, 'page=projects', width: width, height: 1600);
      final teams = find.byType(TeamFaces);
      expect(teams, findsNWidgets(3), reason: 'at $width');
      for (final team in teams.evaluate()) {
        expect(team.size!.height, 26, reason: 'at $width');
      }
    }
  });

  testWidgets('Enter sends what is written to an agent', (tester) async {
    await studio.open(tester, 'page=chat&id=quill', width: 1440);
    final field = find.byType(EditableText).last;
    await tester.enterText(field, 'Is the brief ready?');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
    expect(words(tester), contains('Is the brief ready?'));
    await letWork(tester);
  });
}
