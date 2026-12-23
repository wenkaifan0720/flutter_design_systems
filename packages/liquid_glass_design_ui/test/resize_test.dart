import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// A window that changes size, or a page that scrolls, while something is open over it.
void main() {
  const phone = Size(390, 844), body = Key('body');
  const sizes = [
    Size(390, 840),
    Size(844, 390),
    Size(1180, 820),
    Size(320, 568),
  ];

  void on(String what, Future<void> Function(WidgetTester t) test) =>
      testWidgets(what, (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = phone;
        addTearDown(t.view.reset);
        await test(t);
      });

  Future<void> resize(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    await t.pumpAndSettle();
  }

  final asked = <bool>[];
  setUp(asked.clear);

  Widget app(Widget Function(bool open, ValueChanged<bool> set) page) {
    var open = false;
    return GlassApp(
      home: GlassScope(
        child: StatefulBuilder(
          builder: (context, setState) => page(open, (value) {
            asked.add(value);
            setState(() => open = value);
          }),
        ),
      ),
    );
  }

  Widget opener(ValueChanged<bool> set) => Align(
    alignment: const Alignment(0, -.6),
    child: GlassButton(onPressed: () => set(true), child: const Text('Open')),
  );

  Widget sheet(bool open, ValueChanged<bool> set, {List<double>? heights}) =>
      GlassSheet(
        open: open,
        onOpenChanged: set,
        heights: heights,
        content: (context) => const SizedBox(
          key: body,
          height: 200,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.all(30),
              child: GlassTextField(semanticLabel: 'Name'),
            ),
          ),
        ),
        child: opener(set),
      );

  Future<void> open(WidgetTester t) async {
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(asked, [true]);
  }

  for (final heights in [
    null,
    const [.5, 1.0],
  ]) {
    on('a sheet stays, with what was typed in it (heights: $heights)', (
      t,
    ) async {
      await t.pumpWidget(
        app((open, set) => sheet(open, set, heights: heights)),
      );
      await open(t);
      await t.enterText(find.byType(EditableText), 'Ada');
      for (final size in sizes) {
        await resize(t, size);
        expect(asked, [true], reason: '$size');
        final field = t.widget<EditableText>(find.byType(EditableText));
        expect(field.controller.text, 'Ada', reason: '$size');
        expect(field.focusNode.hasPrimaryFocus, isTrue, reason: '$size');
        expect(
          (Offset.zero & size).contains(t.getCenter(find.byType(EditableText))),
          isTrue,
          reason: '$size',
        );
      }
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(asked, [true, false]);
      expect(find.byType(EditableText), findsNothing);
    });
  }

  on('a sheet stays at the height it had', (t) async {
    await t.pumpWidget(
      app((open, set) => sheet(open, set, heights: const [.5, 1])),
    );
    await open(t);
    double share() =>
        t.getSize(find.byKey(body)).height / t.view.physicalSize.height;
    for (final size in [...sizes, phone]) {
      await resize(t, size);
      // It covers a phone on its side, and is half as high again once that is upright.
      expect(
        share(),
        size == const Size(844, 390) ? greaterThan(.9) : closeTo(.5, .05),
        reason: '$size',
      );
    }
    await t.drag(find.byType(GlassTextField), const Offset(0, -500));
    await t.pumpAndSettle();
    for (final size in [phone, ...sizes, phone]) {
      await resize(t, size);
      expect(share(), greaterThan(.85), reason: '$size');
    }
  });

  on('a system back closes a sheet after the window changed', (t) async {
    await t.pumpWidget(app(sheet));
    await open(t);
    await resize(t, sizes[1]);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(asked, [true, false]);
  });

  on('sheets on sheets all stay, and close one by one', (t) async {
    var inner = false;
    late StateSetter set;
    await t.pumpWidget(
      app(
        (open, setOuter) => GlassSheet(
          open: open,
          onOpenChanged: setOuter,
          content: (context) => StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return GlassSheet(
                open: inner,
                onOpenChanged: (value) => setState(() => inner = value),
                content: (context) =>
                    const SizedBox(height: 200, child: Text('Inner')),
                child: const SizedBox(height: 400, child: Text('Outer')),
              );
            },
          ),
          child: opener(setOuter),
        ),
      ),
    );
    await open(t);
    set(() => inner = true);
    await t.pumpAndSettle();
    for (final size in sizes) {
      await resize(t, size);
      expect(inner, isTrue);
      expect(asked, [true]);
      expect(find.text('Inner'), findsOneWidget);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(inner, isFalse);
    expect(asked, [true]);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(asked, [true, false]);
  });

  on('a sheet stays while the page behind it scrolls', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      app(
        (open, set) => ListView(
          controller: scroll,
          children: [
            SizedBox(height: 500, child: sheet(open, set)),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    await open(t);
    scroll.animateTo(
      200,
      duration: const Duration(milliseconds: 200),
      curve: Curves.linear,
    );
    await t.pumpAndSettle();
    expect(scroll.offset, 200);
    expect(asked, [true]);
  });

  on('a confirmation dialog and a popover stay, beside what they point at', (
    t,
  ) async {
    for (final dialog in [true, false]) {
      asked.clear();
      await t.pumpWidget(
        KeyedSubtree(
          key: ValueKey(dialog),
          child: app(
            (open, set) => dialog
                ? GlassConfirmationDialog(
                    open: open,
                    onOpenChanged: set,
                    title: 'Inside',
                    actions: [
                      GlassAlertAction(label: 'Delete', onPressed: () {}),
                    ],
                    child: opener(set),
                  )
                : Align(
                    alignment: const Alignment(0, -.6),
                    child: GlassPopover(
                      open: open,
                      onOpenChanged: set,
                      content: (context) => const SizedBox(
                        width: 200,
                        height: 100,
                        child: Text('Inside'),
                      ),
                      child: GlassButton(
                        onPressed: () => set(true),
                        child: const Text('Open'),
                      ),
                    ),
                  ),
          ),
        ),
      );
      await open(t);
      for (final size in [...sizes, phone]) {
        await resize(t, size);
        expect(asked, [true], reason: '$dialog $size');
        final at = t.getRect(find.text('Inside'));
        expect(
          (Offset.zero & size).contains(at.topLeft),
          isTrue,
          reason: '$dialog $size $at',
        );
      }
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(asked, [true, false]);
      t.view.physicalSize = phone;
    }
  });

  on('the keyboard goes back to what opened a popover after a resize', (
    t,
  ) async {
    await t.pumpWidget(
      app(
        (open, set) => Center(
          child: GlassPopover(
            open: open,
            onOpenChanged: set,
            content: (context) => const SizedBox(width: 200, height: 100),
            child: GlassButton(
              autofocus: true,
              onPressed: () => set(true),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final button = FocusManager.instance.primaryFocus;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(asked, [true]);
    expect(button!.hasFocus, isFalse);
    await resize(t, sizes[1]);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(asked, [true, false]);
    expect(button.hasPrimaryFocus, isTrue);
  });

  // On the page, and on a sheet, where another popover lies around it.
  for (final onSheet in [false, true]) {
    final where = onSheet ? 'on a sheet' : 'on the page';

    Future<void> show(WidgetTester t, Widget part) async {
      await t.pumpWidget(
        GlassApp(
          home: GlassScope(
            child: onSheet
                ? GlassSheet(
                    open: true,
                    content: (context) =>
                        SizedBox(height: 300, child: Center(child: part)),
                    child: const SizedBox.expand(),
                  )
                : Center(child: part),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    // Opens, closes as the window changes, and opens again.
    Future<void> closes(WidgetTester t, Future<void> Function() open) async {
      for (final size in [sizes.first, phone]) {
        await open();
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget, reason: '$size');
        await resize(t, size);
        expect(find.text('Copy'), findsNothing, reason: '$size');
        expect(find.text('Open'), findsOneWidget);
      }
    }

    final copy = GlassMenuItem(label: 'Copy', onSelected: () {});

    on('a menu closes, $where', (t) async {
      await show(
        t,
        GlassMenu(
          items: [GlassMenuItem(label: 'Copy', onSelected: () {})],
          child: const Text('Open'),
        ),
      );
      await closes(t, () => t.tap(find.text('Open')));
    });

    on("a desktop's menu closes, $where", (t) async {
      await show(
        t,
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: GlassMenu(
            items: [GlassMenuItem(label: 'Copy', onSelected: () {})],
            child: const Text('Open'),
          ),
        ),
      );
      await closes(
        t,
        () => t.tap(find.text('Open'), kind: PointerDeviceKind.mouse),
      );
    });

    on('a context menu closes and puts back what it lifted, $where', (t) async {
      await show(t, GlassContextMenu(items: [copy], child: const Text('Open')));
      double shown() => t
          .widgetList<Opacity>(
            find.ancestor(
              of: find.text('Open'),
              matching: find.byType(Opacity),
            ),
          )
          .fold(1, (all, one) => all * one.opacity);
      await closes(t, () async {
        expect(shown(), 1);
        final finger = await t.startGesture(t.getCenter(find.text('Open')));
        await t.pump(const Duration(seconds: 1));
        await finger.up();
      });
      expect(shown(), 1);
    });
  }

  on('the menu of a menu bar closes', (t) async {
    t.view.physicalSize = sizes[2];
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.linux,
        child: GlassApp(
          home: GlassScope(
            child: GlassMenuBar(
              menus: [
                GlassMenuItem.submenu(
                  label: 'Edit',
                  items: [GlassMenuItem(label: 'Copy', onSelected: () {})],
                ),
              ],
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    for (final size in [const Size(1000, 700), sizes[2]]) {
      await t.tap(find.text('Edit'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      await resize(t, size);
      expect(find.text('Copy'), findsNothing);
    }
  });
}
