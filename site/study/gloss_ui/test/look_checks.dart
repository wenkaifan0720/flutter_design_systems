import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart' show GlossGroundScope;
import 'package:gloss_ui/gloss_ui.dart'
    show GlossBar, GlossButton, GlossColors, GlossSurface, GlossTheme;
import 'package:stint_core/stint_core.dart';
import 'package:stint_gloss/design/presets/grand_piano.dart' as piano;
import 'package:stint_gloss/fonts.dart';
import 'package:stint_gloss/stint_gloss.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/entries.dart';
import '../../stint_core/test/support/screen.dart';

// What is Gloss's own on the pages: the toolbar over the window, the source list,
// the drawer a task slides out in, wells that add up, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintGloss(launch: launch, repository: repository),
    loadFonts: loadGlossSiteFonts,
  );
  checkEnds(studio, design: 'gloss_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkTimeKeys(studio, GlossButton);

  testWidgets(
    "Grand piano's bars are black by day round a page of ivory, and it "
    'takes no palette',
    (tester) async {
      for (final width in [402.0, 1440.0]) {
        await studio.open(
          tester,
          'page=tasks&preset=grand_piano&palette=rose&theme=day',
          width: width,
        );
        GlossColors on(Finder finder) =>
            GlossTheme.of(tester.element(finder)).colors;
        final own = piano.grandPianoColors(Brightness.light);
        expect(on(find.text('Send the materials list')), own);
        for (final bar in find.byType(GlossBar).evaluate()) {
          expect(
            GlossTheme.of(bar).colors.page.computeLuminance(),
            lessThan(.02),
          );
        }
        expect(find.byType(GlossBar), findsWidgets);
        // And a phone's clock over them is light.
        expect(SystemChrome.latestStyle!.statusBarBrightness, Brightness.dark);
      }
    },
  );

  testWidgets('the time of the running task stands once on every page of a '
      'desktop', (tester) async {
    for (final page in ['today', 'tasks', 'time', 'projects', 'settings']) {
      await studio.open(tester, 'page=$page', width: 1440);
      expect(find.text('01:42:00'), findsOne, reason: page);
    }
    // A phone has it on Today alone.
    await studio.open(tester, 'page=today', width: 402);
    expect(find.text('01:42:00'), findsOne);
    await studio.open(tester, 'page=tasks', width: 402);
    expect(find.text('01:42:00'), findsNothing);
  });

  testWidgets('a well adds up what lies in it', (tester) async {
    int minutes(String text) {
      final parts = RegExp(r'^(?:(\d+)h)?\s?(?:(\d+)m)?$').firstMatch(text)!;
      return int.parse(parts[1] ?? '0') * 60 + int.parse(parts[2] ?? '0');
    }

    final figure = RegExp(r'^(\d+h( \d+m)?|\d+m)$');
    List<int> beside(Finder total) {
      final well = tester.getRect(
        find.ancestor(of: total, matching: find.byType(GlossGroundScope)).first,
      );
      return [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final said?
              when figure.hasMatch(said) &&
                  well.contains(tester.getCenter(find.byWidget(e.widget))))
            minutes(said),
      ];
    }

    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 2400);
      final plan = beside(find.text(w.total));
      expect(plan, hasLength(5), reason: 'at $width');
      expect(plan.take(4).reduce((a, b) => a + b), plan.last);
    }
    // Every day before its entries, and the week at the foot.
    await studio.open(tester, 'page=time', width: 1440, height: 2400);
    final week = beside(find.text(w.weekTotal).last);
    final total = week.last, lines = week.sublist(0, week.length - 1);
    expect(lines.reduce((a, b) => a + b), 2 * total);
  });

  testWidgets('the toolbar has the places, the source list the projects and '
      'the chats, none cut', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    List<Rect> named(String name) => [
      for (final e in find.text(name).evaluate())
        tester.getRect(find.byWidget(e.widget)),
    ];
    for (final place in [Place.today, Place.tasks, Place.time]) {
      expect(
        named(w.nameOf(place)).where((r) => r.bottom < 70),
        hasLength(1),
        reason: place.name,
      );
    }
    for (final name in [
      'Open studio',
      'Field guide',
      'Workshop series',
      w.allProjects,
      'Tally',
      'Noor Haddad',
      'Pin',
      'Sam, Inez',
      'Quill',
    ]) {
      final listed = named(name).where((r) => r.left < 244 && r.top > 70);
      expect(listed, isNotEmpty, reason: name);
      expect(listed.first.right, lessThan(244), reason: name);
    }
  });

  for (final width in [834.0, 1024.0, 1440.0, 1920.0, 2560.0]) {
    for (final more in ['', '&lang=ar', '&scale=1.5', '&scale=2']) {
      testWidgets('the bar at ${width.round()}$more: the name, the search in '
          'the middle, every key at the end', (tester) async {
        await studio.open(tester, 'page=today$more', width: width);
        final rtl = more == '&lang=ar';
        final w = StintWords(rtl ? StintLanguage.ar : StintLanguage.en);
        // From the start of the line, whichever way it runs.
        Rect at(Finder of) {
          final r = tester.getRect(of);
          return rtl
              ? Rect.fromLTRB(width - r.right, r.top, width - r.left, r.bottom)
              : r;
        }

        Rect? named(String name) => [
          for (final e in find.text(name).evaluate())
            if (tester.getRect(find.byWidget(e.widget)).bottom < 100)
              at(find.byWidget(e.widget)),
        ].firstOrNull;

        final name = at(find.text('Stint'));
        final search = named(w.searchOrAsk)!;
        final places = [
          for (final place in Place.values) ?named(w.nameOf(place)),
        ]..sort((a, b) => a.left.compareTo(b.left));
        final add = named(w.startNew)!;
        expect(name.left, closeTo(22, .5));
        // Nothing touches what is beside it, the name first and New last.
        final line = [
          name,
          if (width > 834) search,
          ...places,
          if (width == 834) search,
          add,
        ];
        for (final (i, part) in line.indexed.skip(1)) {
          expect(part.left - line[i - 1].right, greaterThan(6));
        }
        // New stands a little apart from the places.
        if (width > 834) {
          expect(
            add.center.dx - places.last.center.dx,
            greaterThan(
              places.last.center.dx - places[places.length - 2].center.dx + 10,
            ),
          );
          final field = tester.getRect(
            find
                .ancestor(
                  of: find.text(w.searchOrAsk).first,
                  matching: find.byType(RawButton),
                )
                .first,
          );
          expect(field.center.dx, closeTo(width / 2, 1));
          expect(field.width, inInclusiveRange(200, 600));
          expect(field.center.dy, closeTo(name.center.dy, 1.5));
        }
        fits(tester, 'the bar');
      });
    }
  }

  // In Spanish at 640 the bar was 36 px too long.
  testWidgets('a narrow bar has all its keys, and Stint where there is room', (
    tester,
  ) async {
    for (final language in StintLanguage.values) {
      final w = StintWords(language);
      for (final scale in ['1', '1.5', '2']) {
        await studio.open(
          tester,
          'page=today&lang=${language.name}&scale=$scale',
          width: 600,
        );
        for (var width = 600.0; width <= 1020; width += 20) {
          studio.resize(tester, width);
          await settle(tester, 600, 300);
          final where = '${language.name}, ${width.round()}, $scale';
          fits(tester, where);
          final names = [
            for (final place in Place.values)
              if (find.text(w.nameOf(place)).evaluate().isNotEmpty)
                w.nameOf(place),
            w.searchOrAsk,
            w.startNew,
          ];
          Rect? inBar(String name) => [
            for (final e in find.text(name).evaluate())
              if (tester.getRect(find.byWidget(e.widget)).bottom < 100)
                tester.getRect(find.byWidget(e.widget)),
          ].firstOrNull;
          final line = [?inBar('Stint'), for (final name in names) ?inBar(name)]
            ..sort((a, b) => a.left.compareTo(b.left));
          expect(line.length, greaterThanOrEqualTo(8), reason: where);
          expect(line.first.left, greaterThanOrEqualTo(6), reason: where);
          expect(line.last.right, lessThanOrEqualTo(width - 6), reason: where);
          for (final (i, part) in line.indexed.skip(1)) {
            expect(
              part.left - line[i - 1].right,
              greaterThan(6),
              reason: where,
            );
          }
          if (language == StintLanguage.es && width == 640 && scale == '1') {
            expect(inBar('Stint'), isNotNull);
          }
        }
      }
    }
  });

  testWidgets(
    "a key's sign can be read on every frame as another place opens",
    (tester) async {
      for (final theme in ['day', 'night']) {
        for (final (width, page) in [(402.0, 'today'), (1440.0, 'time')]) {
          await studio.open(tester, 'page=$page&theme=$theme', width: width);
          // Each sign in a bar, and the face under it.
          void read(String at) {
            final signs = find
                .descendant(
                  of: find.byType(GlossBar),
                  matching: find.byType(Icon),
                )
                .evaluate();
            expect(signs.length, greaterThan(3));
            for (final sign in signs) {
              final face = sign
                  .findAncestorWidgetOfExactType<GlossSurface>()
                  ?.decoration
                  .middle
                  .computeLuminance();
              if (face == null) continue;
              final icon = sign.widget as Icon;
              final ink = (icon.color ?? IconTheme.of(sign).color!)
                  .computeLuminance();
              expect(
                (math.max(ink, face) + .05) / (math.min(ink, face) + .05),
                greaterThan(2.5),
                reason: '$icon $at, $theme, $width',
              );
            }
          }

          read('at rest');
          tester.semantics.tap(control(starting(w.tasks)).first);
          for (var ms = 0; ms < 400; ms += 16) {
            await tester.pump(const Duration(milliseconds: 16));
            read('after $ms ms');
          }
        }
      }
    },
  );

  testWidgets('a task of the list slides out beside it', (tester) async {
    await studio.open(tester, 'page=tasks&layout=list', width: 1440);
    await tester.tap(find.text('Edit the walking route'));
    await settle(tester);
    final list = tester.getRect(find.text(w.tasks).last);
    final drawer = tester.getRect(find.text(w.taskDetail));
    expect(drawer.left, greaterThan(list.right));
    expect(find.text('Confirm the print workshop'), findsOne);
    fits(tester, 'the drawer');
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
