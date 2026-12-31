// The texts of a design system fit where they are longer than in English: every
// example of the documentation in German and Russian, in the look's own fonts,
// on a window 360 wide at 200 % text size, as it is and with what its first
// buttons open. An example that has no room in English either is left to its
// own tests.
import 'package:design_system_examples/generated/all.dart';
import 'package:design_system_examples/preview_look.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import 'look_fonts.dart';

const _presses = 3;
const _settled = Duration(milliseconds: 600);

/// What goes wrong in the [examples] of [look] in the language [code], by the
/// example.
Future<Map<String, String>> _wrong(
  WidgetTester tester,
  PreviewLook look,
  Iterable<String> examples,
  String code,
) async {
  final wrong = <String, String>{};
  for (final name in examples) {
    for (var press = -1; press < _presses; press++) {
      void take() {
        for (
          Object? fault = tester.takeException();
          fault != null;
          fault = tester.takeException()
        ) {
          wrong[name] ??= '$fault'.split('\n').first;
        }
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pump(_settled);
      await tester.pumpWidget(
        look.wrapTheme(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => Localizations.override(
            context: context,
            locale: Locale(code),
            delegates: RawWidgetsLocalizations.delegates,
            child: child,
          ),
          Center(child: Builder(builder: look.examples[name]!)),
        ),
      );
      await tester.pump(_settled);
      take();
      if (press < 0) continue;
      final buttons = <int>[];
      void visit(SemanticsNode node) {
        if (node.getSemanticsData().hasAction(SemanticsAction.tap)) {
          buttons.add(node.id);
        }
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
      visit(owner.rootSemanticsNode!);
      if (buttons.length <= press) break;
      owner.performAction(buttons[press], SemanticsAction.tap);
      await tester.pump();
      await tester.pump(_settled);
      await tester.pump(_settled);
      take();
    }
  }
  return wrong;
}

void main() {
  setUpAll(loadLookFonts);

  for (final MapEntry(key: id, value: look) in allExamples.entries) {
    // Flutter's own libraries, whose texts Flutter translates.
    if (const {'material', 'cupertino'}.contains(id)) continue;
    testWidgets('$id: long words fit', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 780)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final semantics = tester.ensureSemantics();
      final wrong = {
        for (final code in const ['de', 'ru'])
          code: await _wrong(tester, look, look.examples.keys, code),
      };
      final english = await _wrong(tester, look, {
        for (final examples in wrong.values) ...examples.keys,
      }, 'en');
      expect({
        for (final MapEntry(key: code, value: examples) in wrong.entries)
          for (final MapEntry(key: name, value: fault) in examples.entries)
            if (!english.containsKey(name)) '$code $name': fault,
      }, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
      semantics.dispose();
    });
  }
}
