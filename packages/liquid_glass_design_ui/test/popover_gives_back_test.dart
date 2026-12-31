import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Where the keyboard is once a popover has closed: on a Mac where it was on the page as it opened, as after an NSPopover on macOS 27.3.
void main() {
  SceneBinding.instance;
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  late FocusNode field, other;
  late bool open;

  setUp(() {
    field = FocusNode(debugLabel: 'the field');
    other = FocusNode(debugLabel: 'the other field');
    open = false;
  });
  tearDown(() {
    field.dispose();
    other.dispose();
  });

  Future<void> show(WidgetTester t) async {
    await ready(t, size: const Size(900, 700));
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: StatefulBuilder(
          builder: (context, set) => Column(
            children: [
              SizedBox(width: 300, child: GlassTextField(focusNode: field)),
              const SizedBox(height: 20),
              SizedBox(width: 300, child: GlassTextField(focusNode: other)),
              const SizedBox(height: 40),
              GlassPopover(
                open: open,
                onOpenChanged: (to) => set(() => open = to),
                content: (context) => const SizedBox(
                  width: 240,
                  height: 120,
                  child: Center(child: GlassTextField()),
                ),
                child: GlassButton(
                  onPressed: () => set(() => open = !open),
                  child: const Text('Filter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> click(WidgetTester t, Finder on) async {
    await t.tap(on, kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
  }

  testWidgets('back in the field it was in', (t) async {
    await show(t);
    await click(t, find.byType(GlassTextField).first);
    expect(field.hasFocus, isTrue);
    await click(t, find.text('Filter'));
    expect(open, isTrue);
    expect(field.hasFocus, isFalse, reason: 'it goes into the popover');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(open, isFalse);
    expect(field.hasFocus, isTrue);
  }, variant: mac);

  for (final right in [false, true]) {
    testWidgets(
      '${right ? 'a menu of the right button' : 'a menu'} leaves it in the field',
      (t) async {
        await ready(t, size: const Size(900, 700));
        final items = [
          GlassMenuItem(label: 'Copy', onPressed: () {}),
          GlassMenuItem(label: 'Find', onPressed: other.requestFocus),
        ];
        await t.pumpWidget(
          GlassApp(
            debugShowCheckedModeBanner: false,
            home: Column(
              children: [
                SizedBox(width: 300, child: GlassTextField(focusNode: field)),
                SizedBox(width: 300, child: GlassTextField(focusNode: other)),
                const SizedBox(height: 40),
                right
                    ? GlassContextMenu(
                        items: items,
                        child: const SizedBox(
                          width: 200,
                          height: 60,
                          child: Text('Edit'),
                        ),
                      )
                    : GlassMenu(items: items, child: const Text('Edit')),
              ],
            ),
          ),
        );
        await t.pumpAndSettle();
        Future<void> openIt() async {
          await t.tap(
            find.text('Edit'),
            kind: PointerDeviceKind.mouse,
            buttons: right ? kSecondaryButton : kPrimaryButton,
          );
          await t.pumpAndSettle();
          expect(find.text('Copy'), findsOneWidget);
        }

        await click(t, find.byType(GlassTextField).first);
        await openIt();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsNothing);
        expect(field.hasFocus, isTrue);
        await openIt();
        await click(t, find.text('Copy'));
        expect(field.hasFocus, isTrue);
        await openIt();
        await click(t, find.text('Find'));
        expect(other.hasFocus, isTrue, reason: 'the row chosen has the word');
      },
      variant: mac,
    );
  }

  testWidgets('where a click beside it went, if that takes it', (t) async {
    await show(t);
    await click(t, find.byType(GlassTextField).first);
    await click(t, find.text('Filter'));
    await click(t, find.byType(GlassTextField).at(1));
    expect(open, isFalse);
    expect(other.hasFocus, isTrue);
  }, variant: mac);

  testWidgets('on the button again, opened with the keys', (t) async {
    await show(t);
    await click(t, find.byType(GlassTextField).at(1));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(open, isTrue);
    final was = FocusManager.instance.primaryFocus;
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(open, isFalse);
    expect(FocusManager.instance.primaryFocus, isNot(was));
    expect(
      find.descendant(
        of: find.byType(GlassButton),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Focus && w.focusNode == FocusManager.instance.primaryFocus,
        ),
      ),
      findsWidgets,
    );
  }, variant: mac);
}
