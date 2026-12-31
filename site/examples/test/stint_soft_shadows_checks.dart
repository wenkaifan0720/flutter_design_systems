// No shadow that the engine blurs, on any page a phone's reader comes to, nor in what
// opens over it. A browser has no program for such a blur when a visit begins: it
// compiles some seven of them, and in a look whose pages have no shadow the first
// menu held the page for up to a second.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:frosted_ui/src/frosted/parts/plain_web.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'looks.dart';

/// Flutter's own, and the one that is drawn with WebAssembly.
const _others = {'material', 'cupertino', 'liquid_glass'};

/// Those that still have some.
const _later = {'one_ui', 'streamline'};

/// The middle of what a screen reader hears as [label] and can be pressed.
Offset? _pressed(WidgetTester tester, String label) {
  Offset? found;
  void visit(SemanticsNode node, Matrix4 to) {
    final here = to.multiplied(node.transform ?? Matrix4.identity());
    final data = node.getSemanticsData();
    if (found == null &&
        data.hasAction(SemanticsAction.tap) &&
        data.label.split('\n').first.toLowerCase() == label.toLowerCase()) {
      found = MatrixUtils.transformRect(here, node.rect).center;
    }
    node.visitChildren((child) {
      visit(child, here);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    Matrix4.identity(),
  );
  return found;
}

void main() {
  const w = StintWords();
  for (final look in looks.where(
    (l) => !_others.contains(l) && !_later.contains(l),
  )) {
    testWidgets('$look: no shadow is blurred', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Frosted Glass draws its shadows without a blur in a browser only.
      frostedOnWeb = true;
      addTearDown(() => frostedOnWeb = false);
      final found = <String>{};
      for (final theme in ['light', 'dark']) {
        for (final (page, press) in [
          ('today', null),
          ('today', w.startNew),
          ('today', w.switchTask),
          ('today', w.searchOrAsk),
          ('tasks', w.filters),
          if (theme == 'light') ...[
            ('tasks', null),
            ('detail', null),
            ('chat', null),
            ('settings', null),
            ('time', null),
          ],
        ]) {
          final app = await tester.runAsync(
            () => studies.openStudy(
              look,
              StintLaunch.fromUri(
                Uri.parse('https://stint.test/?page=$page&theme=$theme'),
              ),
            ),
          );
          await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
          Future<void> rest() async {
            for (var i = 0; i < 4; i++) {
              await tester.pump(const Duration(milliseconds: 400));
            }
          }

          await rest();
          if (press != null) {
            final at = _pressed(tester, press);
            if (at == null) continue;
            await tester.tapAt(at);
            await rest();
          }
          final report = await tester.runDesignCheck(
            DesignBlurCheck(label: look, mostOnWeb: 0),
          );
          found.addAll([
            for (final problem in report.problems)
              '$page${press == null ? '' : ', $press'}: $problem',
          ]);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
      }
      expect(found, isEmpty, reason: found.join('\n'));
    });
  }
}
