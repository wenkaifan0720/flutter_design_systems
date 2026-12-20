// Every stop Tab makes on a task's page is one a screen reader hears: the
// node it has there says it holds the focus, so it follows Tab onto it, and
// on the web the browser's focus goes there too. A row a look reads in words
// of its own (a reminder's time, the account at the sidebar's foot, a date
// field) still says when Tab is on it. Each stop is a node of its own, not
// one merged into the stop before (a row's "more" key, a stepper's keys); a
// text entry says whether it takes typing (on the web, one that says nothing
// is a disabled input); and an entry keeps its editor as it takes the focus
// (built anew, on the web the browser's focus left it).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// The node a screen reader has for [focus]: its own or, merged, the one it
/// is merged into, which the browser's focus goes to on the web.
SemanticsNode? heardNode(FocusNode focus) {
  RenderObject? box = focus.context?.findRenderObject();
  while (box != null && box.debugSemantics == null) {
    box = box.parent;
  }
  var node = box?.debugSemantics;
  while (node != null && node.isMergedIntoParent) {
    node = node.parent;
  }
  return node;
}

/// The editors on the page.
Set<EditableTextState> editors(WidgetTester tester) => tester
    .stateList<EditableTextState>(
      find.byType(EditableText, skipOffstage: false),
    )
    .toSet();

void main() {
  for (final look in looks) {
    testWidgets('$look at 1440: every Tab stop is heard', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(1440, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(
          look,
          StintLaunch(place: Place.tasks, detail: true),
        ),
      );
      await tester.pumpWidget(app!);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      final seen = <FocusNode>[];
      final faults = <String>[];
      SemanticsNode? last;
      for (var i = 0; ; i++) {
        expect(i, lessThan(400), reason: 'Tab never came round');
        final before = editors(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 50));
        final focus = FocusManager.instance.primaryFocus!;
        if (seen.contains(focus)) break;
        seen.add(focus);
        final where =
            '${seen.length}: ${focus.context?.widget.runtimeType} '
            'in ${focus.context?.findAncestorWidgetOfExactType<StintPane>()?.kind.name ?? 'chrome'}';
        final node = heardNode(focus);
        final flags = node?.getSemanticsData().flagsCollection;
        if (flags?.isFocused != Tristate.isTrue) {
          faults.add('$where: not heard');
        }
        if (node != null && identical(node, last)) {
          faults.add('$where: the node of the stop before');
        }
        if (flags?.isTextField ?? false) {
          if (flags!.isEnabled == Tristate.none) {
            faults.add('$where: an entry that says nothing of typing');
          }
          final editor = focus.context?.widget is EditableText
              ? (focus.context! as StatefulElement).state
              : focus.context?.findAncestorStateOfType<EditableTextState>();
          if (editor != null && !before.contains(editor)) {
            faults.add('$where: an editor built anew');
          }
        }
        last = node;
      }
      expect(faults, isEmpty, reason: 'stops a screen reader does not hear');
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final look in looks) {
    testWidgets(
      '$look at 1440: every text node on a task says whether it takes typing',
      (tester) async {
        final semantics = tester.ensureSemantics();
        tester.view
          ..physicalSize = const Size(1440, 3000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final silent = <String>[];
        for (final view in TaskView.values) {
          final app = await tester.runAsync(
            () => studies.openStudy(
              look,
              StintLaunch(place: Place.tasks, detail: true, taskView: view),
            ),
          );
          await tester.pumpWidget(app!);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          // Every text node on the page, an entry's own or one a part
          // wraps round it.
          var root = tester.getSemantics(find.byType(EditableText).first);
          while (root.parent != null) {
            root = root.parent!;
          }
          void walk(SemanticsNode node) {
            final data = node.getSemanticsData();
            if (data.flagsCollection.isTextField &&
                data.flagsCollection.isEnabled == Tristate.none) {
              silent.add('${view.name}: "${data.label}"');
            }
            node.visitChildren((child) {
              walk(child);
              return true;
            });
          }

          walk(root);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
        expect(
          silent,
          isEmpty,
          reason: 'entries the web makes disabled inputs',
        );
        semantics.dispose();
      },
    );
  }
}
