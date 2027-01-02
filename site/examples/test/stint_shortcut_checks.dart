// Every edition takes its shortcuts, and writes them, with the platform's key:
// Command (⌘) on macOS and iOS, Ctrl elsewhere. The other one opens nothing: on a
// Mac Control with a letter belongs to the text fields.

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import '../../study/stint_core/test/support/screen.dart' show shortcut;
import '../../study/stint_core/test/support/shares.dart';
import 'looks.dart';
import 'open_plain.dart';

/// Flutter's own two keep their own tests (study_test).
const references = {'material', 'cupertino'};

/// These name their keys only in the hover label of the button that opens the
/// search. Windows 95 also has them in its menus.
const keysOnHover = {
  'frosted',
  'mac_os_9',
  'material_expressive',
  'weui',
  'windows_95',
};

/// Terminal shows no key hints on touch input (`termKeysShown`).
const noKeysOnTouch = {'terminal'};

/// Liquid Glass writes none on a page, as Apple's apps don't: there they
/// stand in the menu bar.
const noKeys = {'liquid_glass'};

/// Liquid Glass still takes both keys.
const bothKeys = {'liquid_glass'};

final apple = RegExp(r'⌘|\bCmd\b|\bCommand[+ ][A-Z]\b');

/// Terminal writes Control as a terminal does: ^K.
final control = RegExp(r'\bCtrl\b|\bControl[+ ][A-Z]\b|\^[A-Z]\b');

void main() {
  for (final look in looks.where((l) => !references.contains(l))) {
    testWidgets(
      "$look: shortcuts are written with the platform's key",
      (tester) async {
        final semantics = tester.ensureSemantics();
        tester.view
          ..physicalSize = const Size(1440, 960)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = await tester.runAsync(
          () => openPlain(
            look,
            const StintLaunch(place: Place.tasks, detail: true),
          ),
        );
        await tester.pumpWidget(app!);
        await settle(tester);
        final focus = FocusManager.instance.primaryFocus;
        await shortcut(tester, LogicalKeyboardKey.keyK, other: true);
        await settle(tester);
        if (!bothKeys.contains(look)) {
          expect(FocusManager.instance.primaryFocus, same(focus));
        }
        // The command palette, where a draft's Save shows its keys.
        await shortcut(tester, LogicalKeyboardKey.keyK);
        await settle(tester);
        final shown = words(tester);
        final commandKey = switch (defaultTargetPlatform) {
          TargetPlatform.macOS || TargetPlatform.iOS => true,
          _ => false,
        };
        final touch = switch (defaultTargetPlatform) {
          TargetPlatform.android ||
          TargetPlatform.fuchsia ||
          TargetPlatform.iOS => true,
          _ => false,
        };
        final right = commandKey ? apple : control;
        final wrong = commandKey ? control : apple;
        if (!keysOnHover.contains(look) &&
            !noKeys.contains(look) &&
            !(touch && noKeysOnTouch.contains(look))) {
          expect(
            shown.where(right.hasMatch),
            isNotEmpty,
            reason: 'no shortcut written with ${commandKey ? '⌘' : 'Ctrl'}',
          );
        }
        expect(shown.where(wrong.hasMatch), isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        semantics.dispose();
      },
      // Each has its key or its touch: the others are as one of these. A look tries
      // both keys, one of them with touch.
      variant: TargetPlatformVariant({
        if (half(look, 0, 0)) ...{TargetPlatform.macOS, TargetPlatform.android},
        if (half(look, 0, 1)) ...{TargetPlatform.iOS, TargetPlatform.windows},
      }),
    );
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// The words on screen and the words read out (labels, tooltips, values).
Set<String> words(WidgetTester tester) {
  final out = <String>{
    for (final element in find.byType(RichText).evaluate())
      (element.widget as RichText).text.toPlainText(
        includeSemanticsLabels: false,
      ),
  };
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    out.addAll([data.label, data.tooltip, data.value, data.hint]);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return out..removeWhere((s) => s.isEmpty);
}
