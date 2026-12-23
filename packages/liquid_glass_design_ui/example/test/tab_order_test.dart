// Tab goes through a part's controls before it moves on to the next part, never back to one it has left.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

void main() {
  testWidgets('on a Mac 1440 wide, Tab finishes each part before the next', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(1440, 900) * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => const Catalogue(),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    String? part() {
      final context = FocusManager.instance.primaryFocus?.context;
      if (context == null) return null;
      String? found;
      context.visitAncestorElements((e) {
        // A bar in a part is the part's; the page's own bar lies in no part.
        if (e.widget is GlassNavigationBar) found ??= 'the bar';
        if (e.widget.key case ValueKey<(String, String)>(
          value: ('part', final name),
        )) {
          found = name;
          return false;
        }
        return true;
      });
      return found;
    }

    final seen = <String>[];
    for (var i = 0; i < 260; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump(const Duration(milliseconds: 50));
      final p = part();
      if (p != null && (seen.isEmpty || seen.last != p)) seen.add(p);
    }
    final back = [
      for (final (i, p) in seen.indexed)
        if (seen.indexOf(p) != i) '$p (after ${seen[i - 1]})',
    ];
    expect(
      back,
      isEmpty,
      reason: 'Tab came back to parts it had left; order: ${seen.join(' > ')}',
    );
    expect(seen.length, greaterThan(20));
    expect(seen.first, 'the bar', reason: 'Tab starts at the top of the page');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
