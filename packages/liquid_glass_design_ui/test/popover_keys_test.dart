import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What a popover does for the keyboard and for screen readers; popover_test looks at its motion.
void main() {
  late bool open;
  late List<String> pressed;
  setUp(() {
    open = false;
    pressed = [];
  });
  final title = find.byKey(const Key('title'));

  Widget page({bool buttons = false}) => Overlay.wrap(
    child: Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Align(
        alignment: Alignment.topCenter,
        child: StatefulBuilder(
          builder: (context, set) => GlassPopover(
            open: open,
            semanticLabel: 'About',
            onOpenChanged: (on) => set(() => open = on),
            content: (context) => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Three walks, twelve photographs'),
                  if (buttons)
                    for (final name in ['Share', 'Save'])
                      GlassButton(
                        onPressed: () => pressed.add(name),
                        child: Text(name),
                      ),
                ],
              ),
            ),
            child: GlassButton(
              key: const Key('title'),
              onPressed: () => set(() => open = !open),
              child: const Text('Field notes'),
            ),
          ),
        ),
      ),
    ),
  );
  bool on(Finder part) {
    final node = FocusManager.instance.primaryFocus;
    return node?.context != null &&
        find
            .ancestor(of: find.byWidget(node!.context!.widget), matching: part)
            .evaluate()
            .isNotEmpty;
  }

  testWidgets(
    'Enter opens it, Escape closes it and the keyboard is back on the button at once',
    (t) async {
      await t.pumpWidget(stage(page()));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(on(title), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(open, isTrue);
      expect(on(title), isFalse, reason: 'the keyboard is in the popover');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pump();
      expect(open, isFalse);
      await t.pump();
      expect(on(title), isTrue, reason: 'back on the button as it goes');
      await t.pumpAndSettle();
      expect(find.text('Three walks, twelve photographs'), findsNothing);
      expect(on(title), isTrue);
    },
  );

  testWidgets('the keyboard stays in it: Tab goes round its buttons', (
    t,
  ) async {
    await t.pumpWidget(stage(page(buttons: true)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    final share = find.widgetWithText(GlassButton, 'Share'),
        save = find.widgetWithText(GlassButton, 'Save');
    expect(on(share), isTrue, reason: 'it starts on the first one');
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(on(save), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(on(share), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(pressed, ['Share']);
    await t.pumpAndSettle();
  });

  testWidgets(
    'a screen reader hears it by its name, and nothing of the page behind it',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(page()));
      expect(find.semantics.byLabel('Field notes'), findsOne);
      await t.tap(title);
      await t.pumpAndSettle();
      expect(find.semantics.byLabel('About'), findsOne);
      expect(find.semantics.byLabel('Field notes'), findsNothing);
      await t.tapAt(const Offset(30, 440));
      await t.pumpAndSettle();
      expect(open, isFalse);
      expect(find.semantics.byLabel('Field notes'), findsOne);
      heard.dispose();
    },
  );
}
