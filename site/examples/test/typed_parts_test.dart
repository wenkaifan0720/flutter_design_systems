// With a screen reader on, what is typed stays, in every part a reader types in
// and in every look. On the web a field is then an element of the page, and the
// browser gives one it hasn't seen as empty: a field that changes its node as a
// button comes beside it, or as it is emptied, loses the letter. Stint's two
// searches are stint_typing_heard_checks.dart's.
import 'package:design_system_examples/generated/typed.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// The nodes a screen reader finds that [wanted] takes, in their order.
  List<SemanticsNode> nodes(
    WidgetTester tester,
    bool Function(SemanticsData data) wanted,
  ) {
    final found = <SemanticsNode>[];
    void look(SemanticsNode node) {
      if (wanted(node.getSemanticsData())) found.add(node);
      // What is merged into a node is not the platform's to see.
      if (node.mergeAllDescendantsIntoThisNode) return;
      node.visitChildren((child) {
        look(child);
        return true;
      });
    }

    look(
      tester
          .binding
          .renderViews
          .single
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    return found;
  }

  List<SemanticsNode> fields(WidgetTester tester) =>
      nodes(tester, (data) => data.flagsCollection.isTextField);

  for (final MapEntry(key: id, value: look) in typedExamples.entries) {
    testWidgets('$id: what is typed stays, in every part', (tester) async {
      tester.view
        ..physicalSize = const Size(700, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }
      }

      final semantics = tester.ensureSemantics();
      var typedIn = 0;
      for (final MapEntry(key: name, value: build) in look.examples.entries) {
        // Flutter's own field: its clear button has no node of its own.
        if (id == 'cupertino' && name.startsWith('search-field/')) continue;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          look.wrapTheme(
            Brightness.light,
            null,
            null,
            GlobalKey<NavigatorState>(),
            (context, child) => child!,
            Builder(builder: build),
          ),
        );
        await settle();
        final entries = find.byType(EditableText);
        for (var i = 0; i < entries.evaluate().length; i++) {
          final entry = entries.at(i);
          if (tester.widget<EditableText>(entry).readOnly) continue;
          await tester.enterText(entry, '');
          await settle();
          final first = fields(tester)[i].id;
          for (final typed in ['1', '12', '']) {
            await tester.enterText(entry, typed);
            await settle();
            expect(
              fields(tester).elementAtOrNull(i)?.id,
              first,
              reason: '$name, field $i, with "$typed"',
            );
          }
          typedIn++;
        }
      }
      expect(typedIn, greaterThan(3), reason: 'the parts were found');
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }

  for (final MapEntry(key: id, value: look) in typedExamples.entries) {
    final numbers = {
      for (final MapEntry(key: name, value: build) in look.examples.entries)
        if (name.startsWith('number-field/')) name: build,
    };
    if (numbers.isEmpty) continue;
    testWidgets('$id: a number is said once, by a field with a name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final MapEntry(key: name, value: build) in numbers.entries) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          look.wrapTheme(
            Brightness.light,
            null,
            null,
            GlobalKey<NavigatorState>(),
            (context, child) => child!,
            Builder(builder: build),
          ),
        );
        await tester.pumpAndSettle();
        final entry = find.byType(EditableText);
        // Two buttons and a figure: no field to say it.
        if (entry.evaluate().isEmpty) continue;
        void says(String when, String value) {
          final saying = nodes(
            tester,
            (data) => data.value.isNotEmpty || data.flagsCollection.isTextField,
          );
          expect(saying, hasLength(1), reason: '$name, $when');
          final data = saying.single.getSemanticsData();
          expect(data.value, value, reason: '$name, $when');
          expect(data.label, isNotEmpty, reason: '$name, $when');
          expect(data.flagsCollection.isTextField, isTrue, reason: name);
        }

        void step(SemanticsAction action) {
          final node = nodes(tester, (data) => data.hasAction(action)).single;
          tester.binding.renderViews.single.owner!.semanticsOwner!
              .performAction(node.id, action);
        }

        says('at rest', '2');
        await tester.enterText(entry, '3');
        await tester.pumpAndSettle();
        says('typed', '3');
        step(SemanticsAction.increase);
        await tester.pumpAndSettle();
        says('after a step up', '4');
        step(SemanticsAction.decrease);
        await tester.pumpAndSettle();
        says('after a step down', '3');
      }
      semantics.dispose();
    });

    testWidgets('$id: a tap over or under a number is the number\'s, one on '
        'its buttons is theirs', (tester) async {
      tester.view
        ..physicalSize = const Size(700, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      for (final MapEntry(key: name, value: build) in numbers.entries) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          look.wrapTheme(
            Brightness.light,
            null,
            null,
            GlobalKey<NavigatorState>(),
            (context, child) => child!,
            Builder(builder: build),
          ),
        );
        await tester.pumpAndSettle();
        final entry = find.byType(EditableText);
        if (entry.evaluate().isEmpty) continue;
        final number = tester.widget<EditableText>(entry);
        Future<void> tap(Offset at) async {
          number.focusNode.unfocus();
          await tester.pumpAndSettle();
          await tester.tapAt(at);
          await tester.pumpAndSettle();
        }

        final node = fields(tester).single;
        var box = node.rect;
        for (SemanticsNode? at = node; at != null; at = at.parent) {
          if (at.transform case final transform?) {
            box = MatrixUtils.transformRect(transform, box);
          }
        }
        for (final at in [
          box.topCenter + const Offset(0, 5),
          box.bottomCenter - const Offset(0, 5),
        ]) {
          await tap(at);
          expect(tester.testTextInput.isVisible, isTrue, reason: '$name, $at');
        }

        final buttons = find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == '_ButtonBox',
        );
        expect(buttons, findsNWidgets(2), reason: name);
        // Ant Design shows them under a pointer only.
        if (buttons.hitTestable().evaluate().length < 2) continue;
        final before = int.parse(number.controller.text);
        await tap(tester.getCenter(buttons.first));
        expect(int.parse(number.controller.text), isNot(before), reason: name);
        expect(tester.testTextInput.isVisible, isFalse, reason: name);
        await tap(tester.getCenter(buttons.last));
        expect(int.parse(number.controller.text), before, reason: name);
        expect(tester.testTextInput.isVisible, isFalse, reason: name);
      }
      semantics.dispose();
    });
  }
}
