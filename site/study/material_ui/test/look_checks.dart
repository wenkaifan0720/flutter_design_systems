import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';
import 'fonts.dart';

// What is Material's own on the pages: one round New, and the list one chooses
// from beside what was chosen.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintMaterial(launch: launch, repository: repository),
    loadFonts: loadRoboto,
  );
  checkEnds(studio, design: 'material_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);

  testWidgets('a phone begins things with one round button', (tester) async {
    for (final (page, begins) in [
      ('today', w.startNew),
      ('tasks', w.newTask),
      ('projects', w.newProject),
      ('time', w.addEntry),
      ('chats', w.newChat),
    ]) {
      await studio.open(tester, 'page=$page');
      expect(find.byType(FloatingActionButton), findsOne, reason: page);
      expect(find.byTooltip(begins), findsOne, reason: page);
    }
    // A page over another has its own acts.
    for (final page in ['detail', 'chat&id=quill', 'project&id=guide']) {
      await studio.open(tester, 'page=$page');
      expect(find.byType(FloatingActionButton), findsNothing, reason: page);
    }
  });

  testWidgets('what one chooses from stands beside what was chosen', (
    tester,
  ) async {
    for (final (page, other) in [
      ('project&id=guide', 'Workshop series'),
      ('chat&id=quill', 'Tally'),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440);
      expect(find.byType(BackButton), findsNothing, reason: page);
      await tester.tap(find.text(other).first);
      await settle(tester);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(other)),
        findsOne,
        reason: page,
      );
      expect(find.byType(NavigationRail), findsOne);
    }
  });

  testWidgets('a page stands in the middle of a wide window', (tester) async {
    for (final page in ['today', 'tasks', 'projects', 'time', 'settings']) {
      await studio.open(tester, 'page=$page', width: 1920);
      final bar = tester.getRect(find.byType(AppBar));
      final title = tester.getRect(
        find
            .descendant(of: find.byType(AppBar), matching: find.byType(Text))
            .first,
      );
      expect(title.left - bar.left, (bar.width - 1200) / 2, reason: page);
    }
  });
}
