import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show LogicalKeyboardKey, SystemChrome;
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';
import '../../stint_core/test/support/switches.dart';
import 'fonts.dart';

// What is Fluent's own on the pages: one bar over all of them, what belongs to a
// page in a pane at the window's end, and forms in a panel there.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintFluent2Design(launch: launch, repository: repository),
    loadFonts: loadFonts,
  );
  checkEnds(studio, design: 'fluent2_design_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);

  testWidgets('the arrows go through the places, which Tab reaches once', (
    tester,
  ) async {
    for (final width in [1440.0, 900.0]) {
      await studio.open(tester, 'page=today', width: width);
      final side = find.byType(StintSide);
      FocusNode at(int place) => Focus.of(
        tester.element(
          find
              .descendant(
                of: find
                    .descendant(
                      of: side,
                      matching: find.byType(Fluent2NavigationDrawerItem),
                    )
                    .at(place),
                matching: find.byType(Fluent2Icon),
              )
              .first,
        ),
      );
      at(0).requestFocus();
      await tester.pump();
      for (final (key, place) in [
        (LogicalKeyboardKey.arrowDown, 1),
        (LogicalKeyboardKey.arrowDown, 2),
        (LogicalKeyboardKey.arrowUp, 1),
        (LogicalKeyboardKey.end, 5),
        (LogicalKeyboardKey.home, 0),
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(at(place).hasPrimaryFocus, isTrue, reason: '$key at $width');
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (var place = 0; place < 6; place++) {
        expect(at(place).hasPrimaryFocus, isFalse, reason: 'Tab at $width');
      }
    }
  });

  testWidgets('one bar over every page begins the same things, what the page '
      'begins first', (tester) async {
    double startOf(String label) =>
        tester.getRect(find.bySemanticsLabel(label).last).left;
    for (final (page, first) in [
      ('today', w.newTask),
      ('tasks', w.newTask),
      ('projects', w.newProject),
      ('project&id=guide', w.newProject),
      ('chat&id=quill', w.newChat),
      ('time', w.addEntry),
      ('settings', w.newTask),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440);
      final all = [w.newTask, w.newProject, w.newChat, w.addEntry];
      for (final name in all) {
        expect(control(name), findsOne, reason: '$name on $page');
        expect(
          startOf(first),
          lessThanOrEqualTo(startOf(name)),
          reason: '$first before $name on $page',
        );
      }
    }
  });

  testWidgets('what belongs to a page stands in a pane at its end', (
    tester,
  ) async {
    for (final (page, inside) in [
      ('detail', w.assignee),
      ('project&id=guide', w.editProject),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440);
      final box = tester.getRect(find.bySemanticsLabel(starting(inside)).last);
      expect(box.left, greaterThan(1440 - 340), reason: page);
    }
  });

  // The title and the switch under the mouse moved as the pane beside the talk
  // came and went.
  checkSwitches(studio, windows: const [(1920, 1080)]);
  testWidgets("a project's three views share one column, in the middle", (
    tester,
  ) async {
    for (final lang in ['en', 'ar']) {
      final rtl = lang == 'ar';
      for (final width in [1920.0, 2560.0]) {
        await studio.open(
          tester,
          'page=project&id=guide&lang=$lang',
          width: width,
          height: 1100,
        );
        final w = StintWords(StintLanguage.forCode(lang));
        final starts = <double>[];
        for (final view in [w.tasks, w.files, w.talk]) {
          await press(tester, starting(view));
          final page = find.byWidgetPredicate(
            (it) => '${it.runtimeType}' == '_Page',
          );
          final all = tester.getRect(page.last);
          final edges = tester
              .widget<Padding>(
                find
                    .descendant(
                      of: page.last,
                      matching: find.byWidgetPredicate(
                        (it) => it is Padding && it.padding.horizontal > 40,
                      ),
                    )
                    .first,
              )
              .padding
              .resolve(rtl ? TextDirection.rtl : TextDirection.ltr);
          final where = '$lang, $width, $view: $all $edges';
          starts.add(rtl ? all.right - edges.right : all.left + edges.left);
          expect(starts.last, starts.first, reason: where);
          expect(all.width - edges.horizontal, lessThanOrEqualTo(1200));
          if (view == w.talk) continue;
          expect(
            edges.left,
            moreOrLessEquals(edges.right, epsilon: 2),
            reason: where,
          );
        }
      }
    }
  });

  testWidgets('a form comes in as a panel at the end, on a phone from below', (
    tester,
  ) async {
    await studio.open(tester, 'page=time', width: 1440);
    await press(tester, w.addEntry);
    expect(tester.getRect(find.byType(Fluent2Sheet)).right, 1440);
    await studio.open(tester, 'page=time');
    await press(tester, w.addEntry);
    expect(find.byType(Fluent2BottomSheet), findsOne);
  });

  testWidgets(
    'High contrast is black and white in light mode too, and takes no '
    'palette',
    (tester) async {
      for (final width in [402.0, 1440.0]) {
        for (final page in [
          'today',
          'tasks',
          'tasks&layout=list',
          'time',
          'projects',
          'project&id=guide',
          'chat&id=tally',
          'settings',
        ]) {
          await studio.open(
            tester,
            'page=$page&preset=high_contrast&palette=berry&theme=day',
            width: width,
          );
          fits(tester, '$page at ${width.round()}');
          final theme = Fluent2Theme.of(
            tester.element(find.byType(Text).first),
          );
          expect(theme.background, const Color(0xFF000000));
          expect(theme.colors.neutralForeground1, const Color(0xFFFFFFFF));
          expect(theme.colors.brandBackground, const Color(0xFFFFFFFF));
          expect(
            SystemChrome.latestStyle!.statusBarBrightness,
            Brightness.dark,
          );
        }
      }
    },
  );

  testWidgets('a key in an outline ends where the card of its question does', (
    tester,
  ) async {
    for (final (style, past) in [('default', 10.5), ('high_contrast', 0.0)]) {
      await studio.open(tester, 'page=today&preset=$style', width: 1440);
      final key = tester.getRect(
        find.bySemanticsLabel(w.openTheTalkIn('Field guide')).first,
      );
      final pick = tester.getRect(
        find.byWidgetPredicate((widget) => widget is Fluent2Select).first,
      );
      expect(
        key.right - pick.right,
        moreOrLessEquals(past, epsilon: .6),
        reason: style,
      );
    }
  });

  testWidgets('a phone and a tablet have the design for phones, a computer the '
      'one chosen', (tester) async {
    // The design, the sizes of its text and of a second line, and its buttons.
    Future<(Fluent2Device, double, double, Fluent2ButtonSize)> shown(
      TargetPlatform platform,
      double width, {
      String style = 'default',
      String? computer,
    }) async {
      debugDefaultTargetPlatformOverride = platform;
      final chosen = StudioTester(
        (launch, repository) => LookAdjustments(
          values: {'device': ?computer},
          child: StintFluent2Design(launch: launch, repository: repository),
        ),
        loadFonts: loadFonts,
      );
      await chosen.open(tester, 'page=today&preset=$style', width: width);
      final button = find.byType(Fluent2Button).last;
      final theme = Fluent2Theme.of(tester.element(button));
      debugDefaultTargetPlatformOverride = null;
      return (
        theme.device,
        theme.body1.fontSize!,
        theme.caption1.fontSize!,
        tester.widget<Fluent2Button>(button).size,
      );
    }

    const ios = TargetPlatform.iOS, mac = TargetPlatform.macOS;
    const windows = Fluent2Device.windows;
    const medium = Fluent2ButtonSize.medium;
    const iPhone = (Fluent2Device.mobile, 17.0, 13.0, medium);
    const onWeb = (Fluent2Device.web, 14.0, 12.0, medium);
    const onWindows = (windows, 14.0, 12.0, medium);
    expect(await shown(ios, 402), iPhone);
    expect(await shown(ios, 834), iPhone);
    expect(await shown(ios, 402, computer: 'windows'), iPhone);
    expect(await shown(TargetPlatform.android, 402), (
      Fluent2Device.mobile,
      16,
      13,
      medium,
    ));
    expect(await shown(mac, 1440), onWeb);
    expect(await shown(mac, 1440, computer: 'windows'), onWindows);
    // A style made for Windows is one on a phone too, in larger sizes.
    expect(await shown(mac, 1440, style: 'desktop'), onWindows);
    expect(await shown(mac, 1440, style: 'desktop', computer: 'web'), onWeb);
    expect(await shown(ios, 402, style: 'desktop'), (
      windows,
      16,
      14,
      Fluent2ButtonSize.large,
    ));
  });

  testWidgets('in high contrast only the chosen view has a line under it', (
    tester,
  ) async {
    await studio.open(
      tester,
      'page=time&preset=high_contrast&theme=night',
      width: 1440,
    );
    Finder lines(Color color) => find.descendant(
      of: find.byType(Fluent2TabList),
      matching: find.byWidgetPredicate(
        (widget) => switch (widget) {
          DecoratedBox(:final BoxDecoration decoration) =>
            decoration.color == color,
          _ => false,
        },
      ),
    );
    expect(lines(const Color(0xFF1AEBFF)), findsOne);
    expect(lines(const Color(0xFFFFFFFF)), findsNothing);
  });

  testWidgets('the places give their names up and take them back', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    double page() => tester.getRect(find.text(w.greeting)).left;
    final before = page();
    await press(tester, 'Collapse navigation');
    expect(find.text(w.projects).hitTestable(), findsNothing);
    expect(control(starting(w.projects)), findsOne);
    expect(page(), lessThan(before));
    await press(tester, 'Expand navigation');
    expect(page(), before);
  });
}
