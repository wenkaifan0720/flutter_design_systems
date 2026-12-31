import 'dart:ui' show Tristate;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';
import 'fonts.dart';

// What is Cupertino's own on the pages: an iPhone's large titles in the row of
// their buttons, and an iPad's side list with a tile for each place.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintCupertino(launch: launch, repository: repository),
    loadFonts: loadSystemFont,
  );
  checkEnds(studio, design: 'cupertino_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  Finder large(String title) => find
      .byWidgetPredicate(
        (v) =>
            v is RichText &&
            v.text.toPlainText() == title &&
            (v.text.style?.fontSize ?? 0) >= 28,
      )
      .first;

  // In Arabic the arrows of the week pointed at each other: iOS has two signs
  // that look alike, and only one of them turns with the text.
  testWidgets('arrows follow the text', (tester) async {
    for (final page in ['time', 'report', 'chat&id=tally']) {
      await studio.open(tester, 'page=$page&lang=ar');
      final arrows = [
        for (final icon in tester.widgetList<Icon>(find.byType(Icon)))
          if (icon.icon case final sign?
              when sign.codePoint == CupertinoIcons.back.codePoint ||
                  sign.codePoint == CupertinoIcons.forward.codePoint)
            sign,
      ];
      expect(arrows, isNotEmpty, reason: page);
      expect(
        arrows.where((sign) => !sign.matchTextDirection),
        isEmpty,
        reason: page,
      );
    }
  });

  testWidgets("a phone's large title stands in the row of its buttons", (
    tester,
  ) async {
    for (final place in Place.tabs) {
      await studio.open(tester, 'page=${place.name}');
      final name = tester.getRect(large(w.nameOf(place)));
      final button = tester.getRect(
        find
            .descendant(
              of: find.byType(CupertinoButton),
              matching: find.byType(Icon),
            )
            .first,
      );
      expect(button.top, lessThan(name.bottom), reason: place.name);
      expect(button.bottom, greaterThan(name.top), reason: place.name);
    }
  });

  // Nothing runs under a phone's bar, so there is nothing to blur: a browser would
  // do it anew in every frame of a page that scrolls.
  testWidgets("a phone's bar blurs nothing", (tester) async {
    for (final place in Place.tabs) {
      await studio.open(tester, 'page=${place.name}');
      expect(find.byType(CupertinoTabBar), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing, reason: place.name);
    }
  });

  testWidgets('an iPad has a tile for each place, and lists what is in it', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 1200);
    for (final place in Place.values) {
      final tile = RegExp('^${w.nameOf(place)}(,|\$)');
      await press(tester, tile);
      expect(
        control(tile).evaluate().any(
          (node) =>
              node.getSemanticsData().flagsCollection.isSelected ==
              Tristate.isTrue,
        ),
        isTrue,
        reason: place.name,
      );
    }
    // The chats and the projects are there beside the one that is open.
    await press(tester, starting('Tally'));
    expect(control(starting('Quill')), findsAtLeast(1));
    await press(tester, starting('Field guide'));
    expect(control(starting('Workshop series')), findsAtLeast(1));
  });

  testWidgets('a title keeps the colour of its place as its page leaves', (
    tester,
  ) async {
    await studio.open(
      tester,
      'page=project&id=guide',
      width: 1440,
      height: 1000,
    );
    final host = tester
        .widget<StudioScope>(find.byType(StudioScope).first)
        .host
        .currentState!;
    Color? ink() =>
        tester.widget<RichText>(large(w.taskDetail)).text.style?.color;
    host.open(host.c.openTasks.first, from: 'guide');
    await settle(tester);
    final own = ink();
    host.leaveTask();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(host.c.place, Place.projects);
    expect(ink(), own);
    await settle(tester);
  });

  testWidgets('a page stands in the middle of a wide window', (tester) async {
    for (final place in [...Place.tabs, Place.settings]) {
      if (place == Place.chats) continue;
      await studio.open(tester, 'page=${place.name}', width: 1920);
      // As wide as at 1440, in the room beside the side list, which is 300 wide.
      expect(
        tester.getRect(large(w.nameOf(place))).left,
        300 + (1620 - 1092) / 2,
        reason: place.name,
      );
    }
  });
}
