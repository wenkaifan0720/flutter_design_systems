// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:flutter/gestures.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => RetroDesktopApp(home: home),
    tooltip: (message, child) =>
        RetroDesktopTooltip(message: message, child: child),
    richTooltip: (words, child) => RetroDesktopTooltip(
      message: 'Timer',
      content: Text(words),
      child: child,
    ),
    iconButton: (name) => RetroDesktopTooltip(
      message: name,
      child: RetroDesktopIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );

  testWidgets('a tooltip is gone as soon as the next one shows', (t) async {
    await t.pumpWidget(
      RetroDesktopApp(
        home: Row(
          children: [
            for (final name in const ['Cut', 'Copy'])
              RetroDesktopTooltip(
                message: 'About $name',
                child: SizedBox(width: 200, height: 40, child: Text(name)),
              ),
          ],
        ),
      ),
    );
    // Whether the tip can be seen.
    bool seen(String message) {
      final tip = find.text(message);
      return tip.evaluate().isNotEmpty &&
          t
              .widgetList<Opacity>(
                find.ancestor(of: tip, matching: find.byType(Opacity)),
              )
              .every((o) => o.opacity > 0);
    }

    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(780, 580));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(find.text('Cut')));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    expect(seen('About Cut'), isTrue);
    await mouse.moveTo(t.getCenter(find.text('Copy')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 20));
    await t.pump(const Duration(milliseconds: 20));
    expect(seen('About Copy'), isTrue);
    expect(seen('About Cut'), isFalse);
    await t.pumpAndSettle();
  });
}
