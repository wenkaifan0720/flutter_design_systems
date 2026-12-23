import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// A row of Today that is about a task opens it: the plan's, the time blocks', the later ones and the team's. The round check and the grabber keep
// their own work, and a drag opens nothing.
void main() {
  final w = StintWords(StintLanguage.en);

  Future<void> open(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 2600);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=today'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        key: UniqueKey(),
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The title in the form of the task that is open, or null where Today still shows.
  String? opened(WidgetTester tester) {
    final views = find.byType(GlassSegmentedControl<TaskView>);
    if (views.evaluate().isEmpty) return null;
    return tester.widget<EditableText>(find.byType(EditableText).first).controller.text;
  }

  Finder rowOf(Finder what) => find.ancestor(of: what, matching: find.byType(GlassListRow)).first;
  Finder under(String header) => find.ancestor(of: find.text(header), matching: find.byWidgetPredicate((x) => x is GlassListSection || x is GlassReorderableSection)).first;

  for (final width in const [402.0, 900.0, 1440.0]) {
    testWidgets('a row about a task opens it, ${width.round()} wide', (tester) async {
      for (final (header, words, task) in [
        (w.todaysPlan, 'Edit the walking route', 'Edit the walking route'),
        (w.timeBlocks, 'Write the introduction', 'Write the introduction'),
        (w.laterThisWeek, 'Send the materials list', 'Send the materials list'),
        (w.teamActivity, 'Noor Haddad', 'Confirm the print workshop'),
      ]) {
        await open(tester, width);
        expect(opened(tester), isNull);
        final row = rowOf(find.descendant(of: under(header), matching: find.textContaining(words)).first);
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tapAt(tester.getCenter(row));
        await tester.pumpAndSettle();
        expect(opened(tester), task, reason: '$header at $width');
      }
    });
  }

  testWidgets('on a desktop Tab reaches a row about a task, and Enter opens it', (tester) async {
    await open(tester, 1440);
    final title = find.descendant(of: find.byType(GlassFocusRing), matching: find.text('Edit the walking route'));
    bool here() => find.ancestor(of: title, matching: find.byWidgetPredicate((x) => x is GlassFocusRing && x.shown)).evaluate().isNotEmpty;
    for (var i = 0; i < 30 && !here(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(here(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened(tester), 'Edit the walking route');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the check, the grabber and a drag open nothing', (tester) async {
    await open(tester, 402);
    final plan = under(w.todaysPlan), route = rowOf(find.descendant(of: plan, matching: find.text('Edit the walking route')));
    final check = find.descendant(of: route, matching: find.byType(GlassCheckCircle));
    expect(tester.widget<GlassCheckCircle>(check).value, isFalse);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(opened(tester), isNull);
    expect(tester.widget<GlassCheckCircle>(check).value, isTrue);

    final row = tester.getRect(route), grabber = Offset(row.right - 26, row.center.dy);
    await tester.tapAt(grabber);
    await tester.pumpAndSettle();
    expect(opened(tester), isNull, reason: 'a tap on the grabber');

    double top(String title) => tester.getTopLeft(find.descendant(of: under(w.todaysPlan), matching: find.text(title))).dy;
    expect(top('Proof the studio map'), lessThan(top('Edit the walking route')));
    final finger = await tester.startGesture(grabber);
    for (var i = 0; i < 12; i++) {
      await finger.moveBy(const Offset(0, -9));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(opened(tester), isNull, reason: 'a drag');
    expect(top('Edit the walking route'), lessThan(top('Proof the studio map')));
  });
}
