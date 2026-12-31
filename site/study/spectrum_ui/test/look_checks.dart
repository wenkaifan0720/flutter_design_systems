import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_spectrum/design/theme.dart';
import 'package:stint_spectrum/stint_spectrum.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Spectrum's own on the pages: white sheets on a grey workspace, what
// belongs to a page on one beside it, and a light that moves while an agent
// works.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintSpectrum(launch: launch, repository: repository),
    loadFonts: spectrumLoadFonts,
  );

  checkEnds(studio, design: 'spectrum_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkHoursTable(studio);

  Finder pane(StintPaneKind kind) =>
      find.byWidgetPredicate((pane) => pane is StintPane && pane.kind == kind);

  const sided = {
    'today': 'the timer and the plan',
    'detail': "the task's fields",
    'time': 'what the week comes to',
    'project&id=guide': 'what the project is about',
    'chat&id=tally': 'what the agent may do',
    'chat&id=noor': 'who it is with',
  };

  testWidgets('what belongs to a page is on a sheet beside it, at the end of '
      'the window', (tester) async {
    for (final width in [1440.0, 2560.0]) {
      for (final MapEntry(key: page, value: what) in sided.entries) {
        await studio.open(tester, 'page=$page', width: width);
        expect(pane(StintPaneKind.side), findsOne, reason: '$page: $what');
        final side = tester.getRect(pane(StintPaneKind.side));
        expect(side.right, width - 8, reason: '$page at $width');
        expect(side.width, 376, reason: '$page at $width');
      }
    }
  });

  testWidgets('without room for two there is one sheet, and nothing is lost', (
    tester,
  ) async {
    for (final width in [402.0, 834.0, 1100.0]) {
      for (final page in sided.keys) {
        await studio.open(tester, 'page=$page', width: width);
        expect(pane(StintPaneKind.side), findsNothing, reason: page);
        fits(tester, '$page at ${width.round()}');
      }
      await studio.open(tester, 'page=today', width: width, height: 3000);
      expect(find.text(w.todaysPlan), findsOne);
      await studio.open(tester, 'page=time', width: width);
      expect(find.text(w.weekTotal), findsOne);
      for (final page in ['project&id=guide', 'chat&id=tally']) {
        await studio.open(tester, 'page=$page', width: width);
        expect(control(starting(w.aboutIt)), findsOne, reason: page);
      }
    }
  });

  testWidgets(
    'the arrow keys go from view to view, with the side and without',
    (tester) async {
      for (final (page, stays) in [
        ('project&id=guide', findsNothing),
        ('time', findsOne),
      ]) {
        await studio.open(tester, 'page=$page', width: 1440);
        expect(pane(StintPaneKind.side), findsOne);
        bool inTabs() {
          var inside = false;
          FocusManager.instance.primaryFocus!.context!.visitAncestorElements((
            above,
          ) {
            inside = above.widget is SpectrumTabs;
            return !inside;
          });
          return inside;
        }

        for (var i = 0; i < 20 && !inTabs(); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        for (final (key, sides) in [
          (LogicalKeyboardKey.arrowRight, stays),
          (LogicalKeyboardKey.arrowLeft, findsOne),
        ]) {
          await tester.sendKeyEvent(key);
          await settle(tester);
          expect(pane(StintPaneKind.side), sides, reason: page);
          expect(
            inTabs(),
            isTrue,
            reason: '$page: the keyboard is in the tabs',
          );
        }
      }
    },
  );

  testWidgets('a page begins where its name does', (tester) async {
    for (final width in [1440.0, 1920.0]) {
      for (final (page, name, edge) in [
        ('today', w.greeting, w.needsYou),
        ('time', w.time, w.timeView(TimeView.timesheet)),
        ('projects', w.projects, w.stageName(ProjectStage.delivered)),
        ('team', w.projects, w.people),
        ('settings', w.settings, w.display),
        ('chat&id=new', w.newChat, w.to),
      ]) {
        await studio.open(tester, 'page=$page', width: width);
        final sheet = pane(StintPaneKind.body);
        double start(String words) => tester
            .getRect(
              find.descendant(of: sheet, matching: find.text(words)).first,
            )
            .left;
        expect(start(edge), start(name), reason: '$page at $width');
      }
    }
  });

  testWidgets('the light moves while an agent works, and stops with it', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=quill', width: 1440);
    bool moves() => tester
        .widget<SpectrumPromptField>(find.byType(SpectrumPromptField))
        .isGenerating;
    expect(moves(), isFalse);
    await write(tester, w.messageTo('Quill'), 'Shorten the introduction');
    await press(tester, w.send);
    expect(moves(), isTrue);
    await letWork(tester);
    expect(moves(), isFalse);

    // Between people it never does.
    await studio.open(tester, 'page=chat&id=noor', width: 1440);
    await write(tester, w.messageTo('Noor Haddad'), 'It is on your desk');
    await press(tester, w.send);
    expect(moves(), isFalse);
  });

  testWidgets('every accent carries white words, and every page fits in it', (
    tester,
  ) async {
    for (final palette in sitePalettes) {
      for (final brightness in Brightness.values) {
        final colors = siteTheme(null, palette.id, brightness).colors;
        final fill = colors.fill(colors.accent).computeLuminance();
        expect(1.05 / (fill + .05), greaterThan(4.5), reason: palette.label);
        await studio.open(
          tester,
          'page=today&palette=${palette.id}&theme=${brightness.name}',
          width: 1440,
        );
        fits(tester, '${palette.label}, ${brightness.name}');
      }
    }
  });
}
