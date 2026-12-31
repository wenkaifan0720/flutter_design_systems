// Every page that opens has a way out: to the other places, or back. In five
// looks the bar of the places was gone from 600 to 1040 wide as soon as a page
// was open, and Settings, which has no way back there, was a dead end.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

/// What a screen reader hears of everything that can be pressed.
List<String> _pressed(WidgetTester tester) {
  final found = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.hasAction(SemanticsAction.tap)) found.add(data.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

void main() {
  const w = StintWords();
  for (final look in looks) {
    testWidgets('$look: from an opened page to the others', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final lost = <String>[];
      for (final page in ['settings', 'detail', 'project&id=guide']) {
        tester.view.physicalSize = const Size(640, 900);
        final app = await tester.runAsync(
          () => studies.openStudy(
            look,
            StintLaunch.fromUri(Uri.parse('https://stint.test/?page=$page')),
          ),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        for (final width in [640.0, 834.0, 1024.0, 1440.0]) {
          tester.view.physicalSize = Size(width, 900);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          final names = _pressed(tester).map((name) => name.toLowerCase());
          if (!names.any(
            (name) => [
              w.nameOf(Place.today),
              w.back,
              w.close,
            ].any((way) => name.startsWith(way.toLowerCase())),
          )) {
            lost.add('$page at ${width.round()}');
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      expect(lost, isEmpty, reason: lost.join(', '));
    });
  }
}
