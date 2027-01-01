import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_northern_lights/stint_northern_lights.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Northern Lights' own on the pages: the sky comes up where an agent is at
// work, each in its own colours, and where Maya is with her timer.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintNorthernLights(launch: launch, repository: repository),
    loadFonts: auroraLoadFonts,
  );

  /// The light in the panel [words] stand on, if there is any.
  AuroraLights? sky(WidgetTester tester, Finder words) {
    final panel = find
        .ancestor(
          of: words,
          matching: find.byWidgetPredicate(
            (widget) => '${widget.runtimeType}' == '_Panel',
          ),
        )
        .evaluate()
        .first;
    AuroraSurface? surface;
    void look(Element element) {
      if (surface != null) return;
      if (element.widget case final AuroraSurface found) {
        surface = found;
      } else {
        element.visitChildren(look);
      }
    }

    panel.visitChildren(look);
    final face = surface!.face;
    return face.flare == null ? null : face.lights;
  }

  checkEnds(studio, design: 'northern_lights_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);
  checkPanels(studio);

  testWidgets('a sign at the side stays beside its words in large text', (
    tester,
  ) async {
    await studio.open(tester, 'page=today&scale=2', width: 1440);
    final signs = find.descendant(
      of: find.byType(StintOpenRow),
      matching: find.byType(AuroraIcon),
    );
    expect(signs, findsAtLeast(6));
    for (final sign in signs.evaluate()) {
      // It is drawn from the top of its box, as wide as the box.
      final box = sign.size!;
      expect(box.width, box.height, reason: '${sign.widget}');
    }
  });

  testWidgets('of those at work only the agents have light, each its own', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 2000);
    final quill = sky(tester, drawn('Describe the pictures').last);
    final tally = sky(tester, drawn('Add up November').last);
    expect(quill, isNotNull);
    expect(tally, isNotNull);
    expect(quill, isNot(tally));
    expect(sky(tester, drawn('Check the specimen captions').last), isNull);
  });

  testWidgets("the sky leaves Maya's timer when it is stopped", (tester) async {
    await studio.open(tester, 'page=today', width: 1440);
    expect(sky(tester, drawn(w.switchTask).first), isNotNull);
    await press(tester, w.stopTimer);
    expect(sky(tester, drawn(w.switchTask).first), isNull);
    await press(tester, w.startTimer);
    expect(sky(tester, drawn(w.switchTask).first), isNotNull);
  });

  testWidgets('a question waits in grey', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    expect(sky(tester, drawn('Check the plant names').first), isNull);
    expect(sky(tester, drawn('Edit the walking route').first), isNull);
    expect(sky(tester, drawn('Add up November').first), isNotNull);
  });
}
