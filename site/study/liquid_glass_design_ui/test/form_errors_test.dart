import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// What a form on a desktop says is wrong stands under what is wrong, from where its words start, and moves nothing beside it.
void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Future<void> open(WidgetTester tester, String query, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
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

  for (final (code, language) in const [('en', StintLanguage.en), ('ar', StintLanguage.ar), ('es', StintLanguage.es)]) {
    final w = StintWords(language), rtl = language == StintLanguage.ar;
    double startOf(Rect r) => rtl ? r.right : r.left;
    // The box of what is typed in the field called [label], from its first word on.
    Finder typed(String label) =>
        find.descendant(of: find.byWidgetPredicate((widget) => widget is GlassTextField && widget.semanticLabel == label), matching: find.byType(EditableText));

    for (final width in const [1100.0, 1440.0]) {
      final at = '$code at ${width.round()}';

      // What is wrong stands under [words], or under the end of a [name] beside them that takes more lines, and over the line to the next row.
      void check(WidgetTester tester, String error, Rect words, {Rect? name}) {
        final said = tester.getRect(find.text(error));
        expect(startOf(said), moreOrLessEquals(startOf(words)), reason: '$error, $at');
        expect(said.top, moreOrLessEquals(math.max(words.bottom + 4, name?.bottom ?? 0), epsilon: .6), reason: 'under it, $error, $at');
        final lines = find
            .byWidgetPredicate((widget) => widget is SizedBox && widget.height == 1)
            .evaluate()
            .map((e) => tester.getRect(find.byElementPredicate((other) => other == e)).top);
        expect(lines.where((y) => y > said.top).reduce(math.min) - said.bottom, moreOrLessEquals(8), reason: 'over the line, $error, $at');
      }

      testWidgets('a task without a title, $at', (tester) async {
        await open(tester, 'page=tasks&lang=$code', width);
        await tester.tap(find.bySemanticsLabel(w.newTask).first);
        await tester.pumpAndSettle();
        final title = typed(w.title), notes = typed(w.notes);
        await tester.enterText(notes, 'A note');
        await tester.pumpAndSettle();
        final before = tester.getRect(title);
        await tester.tap(find.text(w.save));
        await tester.pumpAndSettle();
        expect(tester.getRect(title), before, reason: 'the field stays');
        check(tester, w.titleError, before);
        // The message goes with the first letter, and the keyboard stays in the field.
        await tester.tap(title);
        await tester.pump();
        final node = tester.widget<EditableText>(title).focusNode;
        await tester.enterText(title, 'P');
        await tester.pumpAndSettle();
        expect(find.text(w.titleError), findsNothing);
        expect(tester.widget<EditableText>(title).focusNode, same(node));
        expect(node.hasFocus, isTrue);
      }, variant: mac);

      testWidgets("a project's budget, $at", (tester) async {
        await open(tester, 'page=project&lang=$code', width);
        final budget = typed(w.budgetInHours), before = tester.getRect(budget);
        final name = tester.getRect(find.text(w.budget).last), used = find.text(w.hoursUsed);
        final gap = tester.getRect(used).top;
        await tester.enterText(budget, '');
        await tester.pumpAndSettle();
        final now = tester.getRect(budget);
        expect((startOf(now), now.top), (startOf(before), before.top), reason: 'the field stays');
        expect(tester.getRect(find.text(w.budget).last), name, reason: 'and its name');
        check(tester, w.budgetError, now, name: name);
        final said = tester.getRect(find.text(w.budgetError));
        expect(tester.getRect(used).top - gap, moreOrLessEquals(said.height + 4, epsilon: .6), reason: 'the row grows by the message');
      }, variant: mac);

      testWidgets('an entry without a note, and one that ends before it starts, $at', (tester) async {
        await open(tester, 'page=time&lang=$code', width);
        await tester.tap(find.bySemanticsLabel(w.addEntry).first);
        await tester.pumpAndSettle();
        final note = typed(w.note);
        tester.widget<GlassDatePicker>(find.byWidgetPredicate((widget) => widget is GlassDatePicker && widget.semanticLabel == w.ends)).onChanged!(DateTime(2026, 11, 17, 1));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel(w.addEntry).last);
        await tester.pumpAndSettle();
        final end = tester.getRect(find.text(w.entryError)), empty = tester.getRect(find.text(w.noteError));
        expect(startOf(end), moreOrLessEquals(startOf(tester.getRect(find.text(w.starts)))), reason: at);
        expect(startOf(empty), moreOrLessEquals(startOf(tester.getRect(note))), reason: at);
      }, variant: mac);

      testWidgets('what the other rows of a task would say, $at', (tester) async {
        await open(tester, 'page=detail&lang=$code', width);
        final draft = tester.widgetList<ListenableBuilder>(find.byType(ListenableBuilder)).map((b) => b.listenable).whereType<TaskDraft>().first;
        draft
          ..setDue(null)
          ..edit(draft.task.copyWith(estimate: 500))
          ..validate(w);
        await tester.pumpAndSettle();
        final due = tester.getRect(find.byWidgetPredicate((widget) => widget is GlassDatePicker && widget.semanticLabel == w.due));
        expect(startOf(tester.getRect(find.text(w.dateError))), moreOrLessEquals(startOf(due)), reason: at);
        // On a desktop the estimate's value stands before its stepper, and what is wrong under the value.
        expect(startOf(tester.getRect(find.text(w.estimateError))), moreOrLessEquals(startOf(tester.getRect(find.ancestor(of: find.byType(GlassStepper), matching: find.byType(Row)).first))), reason: at);
      }, variant: mac);
    }
  }
}
