// With a screen reader on, what is typed stays. On the web a field is then an
// element of the page, and the browser gives one it hasn't seen as empty: a
// field that changed its node with the first letter, as its clear button came,
// lost every letter. In each look the search on Tasks and the one over the app
// keep their node, on a phone and in a computer's window.
import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import '../../study/stint_core/test/support/screen.dart' show shortcut;
import 'looks.dart';

void main() {
  /// The text fields a screen reader finds, in their order.
  List<SemanticsNode> fields(WidgetTester tester) {
    final found = <SemanticsNode>[];
    void look(SemanticsNode node) {
      if (node.getSemanticsData().flagsCollection.isTextField) found.add(node);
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

  for (final id in looks) {
    for (final (device, size) in [
      ('a phone', const Size(402, 874)),
      ('a desktop', const Size(1440, 900)),
    ]) {
      testWidgets('$id: what is typed stays, on $device', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Future<void> settle() async {
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
        }

        final launch = StintLaunch.fromUri(
          Uri.parse('https://stint.example/?page=tasks&theme=day'),
        );
        final app = await tester.runAsync(
          () => studies.openStudy(id, launch.sharing(StintSettings(launch))),
        );
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(app!);
        await settle();

        Future<void> typeIn(Finder field, SemanticsNode Function() node) async {
          await tester.tap(field, warnIfMissed: false);
          await settle();
          final first = node().id;
          for (final typed in ['m', 'ma', 'map', '']) {
            await tester.enterText(field, typed);
            await settle();
            expect(node().id, first, reason: 'with "$typed"');
            expect(node().getSemanticsData().value, typed);
          }
        }

        await typeIn(
          find.byType(EditableText).first,
          () => fields(tester).first,
        );
        await shortcut(tester, LogicalKeyboardKey.keyK);
        await settle();
        await typeIn(find.byType(EditableText).last, () => fields(tester).last);

        semantics.dispose();
        debugDefaultTargetPlatformOverride = null;
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });
    }
  }
}
