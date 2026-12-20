// Every stop Tab makes on a task's page is one a screen reader hears: the
// node it has there says it holds the focus, so it follows Tab onto it, and
// on the web the browser's focus goes there too. A row a look reads in words
// of its own (a reminder's time, the account at the sidebar's foot, a date
// field) still says when Tab is on it.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// Whether the node a screen reader has for [focus] says it holds the focus.
bool heard(FocusNode focus) {
  RenderObject? box = focus.context?.findRenderObject();
  while (box != null) {
    final node = box.debugSemantics;
    if (node != null) {
      return node.getSemanticsData().flagsCollection.isFocused ==
          Tristate.isTrue;
    }
    box = box.parent;
  }
  return false;
}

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
      final silent = <String>[];
      for (var i = 0; ; i++) {
        expect(i, lessThan(400), reason: 'Tab never came round');
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 50));
        final focus = FocusManager.instance.primaryFocus!;
        if (seen.contains(focus)) break;
        seen.add(focus);
        if (!heard(focus)) {
          silent.add(
            '${seen.length}: ${focus.context?.widget.runtimeType} '
            'in ${focus.context?.findAncestorWidgetOfExactType<StintPane>()?.kind.name ?? 'chrome'}',
          );
        }
      }
      expect(silent, isEmpty, reason: 'stops a screen reader does not hear');
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
