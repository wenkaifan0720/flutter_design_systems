import 'package:flutter/gestures.dart';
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

  Widget page({bool buttons = false, List<Widget> foot = const []}) =>
      Overlay.wrap(
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Column(
            children: [
              StatefulBuilder(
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
              const Spacer(),
              ...foot,
            ],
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

  // AppKit's popover, measured: a click elsewhere closes it and is the page's; on its own button it closes it and doesn't open it again. An
  // iPhone's only closes at a tap, filmed.
  for (final mac in [true, false]) {
    testWidgets(
      mac
          ? 'on a Mac a click on another button closes it and presses that button'
          : 'a tap on another button only closes it',
      (t) async {
        final field = FocusNode();
        addTearDown(field.dispose);
        final all = page(
          foot: [
            GlassTextField(key: const Key('field'), focusNode: field),
            GlassButton(
              onPressed: () => pressed.add('Other'),
              child: const Text('Other'),
            ),
          ],
        );
        // WidgetsApp puts this round every app: a click beside a popover is heard there.
        await t.pumpWidget(
          TapRegionSurface(
            child: stage(
              mac
                  ? GlassSizes.desktop(child: all)
                  : GlassSizes.touch(child: all),
            ),
          ),
        );
        Future<void> click(Finder part) async {
          await t.tapAt(
            t.getCenter(part),
            kind: mac ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
          );
          await t.pumpAndSettle();
        }

        await click(title);
        expect(open, isTrue);
        await click(find.text('Other'));
        expect(open, isFalse);
        expect(pressed, mac ? ['Other'] : isEmpty);
        await click(title);
        expect(open, isTrue);
        await click(title);
        expect(open, isFalse, reason: 'its own button');
        await click(title);
        await click(find.byKey(const Key('field')));
        expect(open, isFalse);
        expect(
          field.hasFocus,
          mac,
          reason: 'the keyboard is where the click was',
        );
      },
    );
  }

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

  group('opened over a page whose field has the on-screen keyboard', () {
    const keyboard = 300.0;
    late List<String> chosen;
    setUp(() => chosen = []);

    // A page with a field; [dialog], what opens is a confirmation dialog. The keyboard is there while a field has the focus.
    Future<FocusNode> show(
      WidgetTester t, {
      bool dialog = false,
      bool reader = false,
      bool field = false,
    }) async {
      final typing = FocusNode();
      addTearDown(typing.dispose);
      addTearDown(t.view.reset);
      void insets() => t.view.viewInsets = FakeViewPadding(
        bottom: t.testTextInput.isVisible
            ? keyboard * t.view.devicePixelRatio
            : 0,
      );
      FocusManager.instance.addListener(insets);
      addTearDown(() => FocusManager.instance.removeListener(insets));
      await t.pumpWidget(
        GlassApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(accessibleNavigation: reader),
              child: Overlay.wrap(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: StatefulBuilder(
                    builder: (context, set) {
                      final button = GlassButton(
                        key: const Key('title'),
                        onPressed: () => set(() => open = true),
                        child: const Text('More'),
                      );
                      void ask(bool on) => set(() => open = on);
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 240,
                            child: GlassTextField(
                              key: const Key('page'),
                              focusNode: typing,
                            ),
                          ),
                          if (dialog)
                            GlassConfirmationDialog(
                              open: open,
                              onOpenChanged: ask,
                              title: 'Discard it?',
                              actions: [
                                GlassAlertAction(
                                  label: 'Discard',
                                  isDestructiveAction: true,
                                  onPressed: () => chosen.add('Discard'),
                                ),
                              ],
                              child: button,
                            )
                          else
                            GlassPopover(
                              open: open,
                              onOpenChanged: ask,
                              content: (context) => SizedBox(
                                width: 200,
                                height: 100,
                                child: Column(
                                  children: [
                                    const Text('Twelve photographs'),
                                    if (field)
                                      const GlassTextField(
                                        key: Key('inside'),
                                        autofocus: true,
                                      ),
                                  ],
                                ),
                              ),
                              child: button,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('page')));
      await t.pumpAndSettle();
      insets();
      await t.pumpAndSettle();
      expect(typing.hasPrimaryFocus, isTrue);
      expect(t.view.viewInsets.bottom, greaterThan(0));
      return typing;
    }

    for (final dialog in [false, true]) {
      final what = dialog ? 'a confirmation dialog' : 'a popover';
      final words = find.text(dialog ? 'Discard it?' : 'Twelve photographs');

      testWidgets('$what leaves the field its focus and the keyboard up', (
        t,
      ) async {
        final typing = await show(t, dialog: dialog);
        await t.tap(title);
        await t.pump();
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 16));
          expect(typing.hasPrimaryFocus, isTrue);
          expect(t.testTextInput.isVisible, isTrue);
        }
        expect(words, findsOneWidget);
        t.testTextInput.enterText('Still here');
        await t.pump();
        expect(find.text('Still here'), findsOneWidget);
        if (dialog) {
          await t.tap(find.text('Discard'));
          await t.pumpAndSettle();
          expect(chosen, ['Discard']);
        } else {
          // Beside it.
          await t.tapAt(const Offset(20, 400));
          await t.pumpAndSettle();
        }
        expect(words, findsNothing);
        expect(typing.hasPrimaryFocus, isTrue);
        expect(t.testTextInput.isVisible, isTrue);
      });

      testWidgets(
        'Escape and Back close $what, and the field keeps the focus',
        (t) async {
          final typing = await show(t, dialog: dialog);
          for (final close in [
            () => t.sendKeyEvent(LogicalKeyboardKey.escape),
            () => t.binding.handlePopRoute(),
          ]) {
            await t.tap(title);
            await t.pumpAndSettle();
            expect(words, findsOneWidget);
            await close();
            await t.pumpAndSettle();
            expect(words, findsNothing);
            expect(typing.hasPrimaryFocus, isTrue);
          }
        },
      );

      testWidgets('with a screen reader $what takes the focus', (t) async {
        final typing = await show(t, dialog: dialog, reader: true);
        await t.tap(title);
        await t.pumpAndSettle();
        expect(words, findsOneWidget);
        expect(typing.hasFocus, isFalse);
      });
    }

    testWidgets('a field in a popover takes the keyboard over', (t) async {
      final typing = await show(t, field: true);
      await t.tap(title);
      await t.pumpAndSettle();
      expect(on(find.byKey(const Key('inside'))), isTrue);
      expect(t.testTextInput.isVisible, isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(open, isFalse);
      expect(typing.hasPrimaryFocus, isTrue, reason: 'back to the page');
    });

    testWidgets('without the on-screen keyboard a popover takes the focus', (
      t,
    ) async {
      final typing = await show(t);
      t.view.viewInsets = FakeViewPadding.zero;
      await t.pumpAndSettle();
      await t.tap(title);
      await t.pumpAndSettle();
      expect(open, isTrue);
      expect(typing.hasFocus, isFalse);
    });
  });

  // A menu over a popover is on its own: a click beside it, or on a row, leaves the popover open.
  testWidgets(
    'on a Mac a click beside a menu opened in it closes the menu alone',
    (t) async {
      final chosen = <String>[], asked = <bool>[];
      var shown = true;
      await t.pumpWidget(
        GlassApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: StatefulBuilder(
              builder: (context, set) => GlassPopover(
                open: shown,
                onOpenChanged: (to) {
                  asked.add(to);
                  set(() => shown = to);
                },
                content: (context) => Padding(
                  padding: const EdgeInsets.all(40),
                  child: GlassMenu(
                    items: [
                      GlassMenuItem(
                        label: 'Copy',
                        onPressed: () => chosen.add('Copy'),
                      ),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('More'),
                    ),
                  ),
                ),
                child: const Text('Filters'),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> click(Offset at) async {
        await t.tapAt(at, kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
      }

      final more = t.getCenter(find.text('More'));
      const beside = Offset(40, 560);
      await click(more);
      expect(find.text('Copy'), findsOneWidget);
      await click(beside);
      expect(find.text('Copy'), findsNothing);
      expect(asked, isEmpty, reason: 'beside the menu');
      await click(more);
      await click(t.getCenter(find.text('Copy')));
      expect(chosen, ['Copy']);
      expect(asked, isEmpty, reason: 'a row of the menu');
      await click(beside);
      expect(asked, [false]);
      expect(find.text('More'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
