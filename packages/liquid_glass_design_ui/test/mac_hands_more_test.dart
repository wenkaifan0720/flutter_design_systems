import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A Mac's sizes under a mouse and the keys: a button held, a second click as a page comes, a sheet in a window that gets smaller, sliders and menus
// right to left, and light and dark changed with a menu open.
void main() {
  SceneBinding.instance;
  const size = Size(900, 600);

  Future<void> page(
    WidgetTester t,
    Widget home, {
    TextDirection way = TextDirection.ltr,
  }) async {
    await ready(t, size: size);
    await t.pumpWidget(
      GlassApp(
        device: GlassDevice.desktop,
        builder: (context, app) =>
            Directionality(textDirection: way, child: app!),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> click(
    WidgetTester t,
    Offset at, {
    int button = kPrimaryButton,
  }) async {
    final mouse = await t.startGesture(
      at,
      kind: PointerDeviceKind.mouse,
      buttons: button,
    );
    await t.pump(const Duration(milliseconds: 40));
    await mouse.up();
  }

  testWidgets(
    'a button held looks the same all the time, and acts as it is let go',
    (t) async {
      var times = 0;
      await page(
        t,
        Center(
          child: GlassButton(
            onPressed: () => times++,
            child: const Text('Send'),
          ),
        ),
      );
      final mouse = await t.startGesture(
        t.getCenter(find.text('Send')),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      final held = await see(t);
      await t.pump(const Duration(seconds: 2));
      expect((await see(t)).changed(held), Rect.zero);
      expect(times, 0);
      await mouse.up();
      await t.pumpAndSettle();
      expect(times, 1);
    },
  );

  testWidgets('a second click as a page comes opens no other', (t) async {
    final nav = GlobalKey<NavigatorState>();
    var opened = 0;
    Widget step(int n) => Center(
      child: GlassButton(
        onPressed: () {
          opened++;
          nav.currentState!.push(
            GlassPageRoute<void>(builder: (_) => step(n + 1)),
          );
        },
        child: Text('Open $n'),
      ),
    );
    await ready(t, size: size);
    await t.pumpWidget(
      GlassApp(device: GlassDevice.desktop, navigatorKey: nav, home: step(1)),
    );
    await t.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await click(t, size.center(Offset.zero));
      await t.pump(const Duration(milliseconds: 60));
    }
    await t.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('a sheet stays in the middle as the window gets smaller', (
    t,
  ) async {
    final got = <String>[];
    await page(
      t,
      GlassSheet(
        open: true,
        onOpenChanged: (_) {},
        content: (context) => SizedBox(
          width: 360,
          height: 200,
          child: Row(
            children: [
              for (final name in ['Cancel', 'Done'])
                GlassButton(onPressed: () => got.add(name), child: Text(name)),
            ],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
    Rect sheet() => t.getRect(
      find.ancestor(of: find.text('Done'), matching: find.byType(Row)).last,
    );
    expect(sheet().center.dx, moreOrLessEquals(450, epsilon: 1));
    t.view.physicalSize = const Size(700, 500) * t.view.devicePixelRatio;
    await t.pumpAndSettle();
    expect(sheet().center.dx, moreOrLessEquals(350, epsilon: 1));
    await click(t, t.getCenter(find.text('Done')));
    await t.pumpAndSettle();
    expect(got, ['Done']);
  });

  testWidgets('right to left a click at the left end of a slider is the most', (
    t,
  ) async {
    var much = 5.0;
    await page(
      t,
      way: TextDirection.rtl,
      StatefulBuilder(
        builder: (context, set) => Center(
          child: SizedBox(
            width: 300,
            child: GlassSlider(
              value: much,
              max: 10,
              semanticLabel: 'Weight',
              onChanged: (to) => set(() => much = to),
            ),
          ),
        ),
      ),
    );
    final line = t.getRect(find.byType(GlassSlider));
    await click(t, line.centerLeft + const Offset(3, 0));
    await t.pumpAndSettle();
    expect(much, greaterThan(9.5));
    await click(t, line.centerRight - const Offset(3, 0));
    await t.pumpAndSettle();
    expect(much, lessThan(.5));
  });

  testWidgets(
    'right to left a submenu opens to the left, by the left arrow too',
    (t) async {
      await page(
        t,
        way: TextDirection.rtl,
        Center(
          child: GlassMenu(
            semanticLabel: 'File',
            items: [
              GlassMenuItem(label: 'New', onPressed: () {}),
              GlassMenuItem.submenu(
                label: 'Export',
                items: [GlassMenuItem(label: 'As text', onPressed: () {})],
              ),
            ],
            child: const SizedBox(width: 60, height: 24, child: Text('File')),
          ),
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pumpAndSettle();
      expect(
        t.getCenter(find.text('As text')).dx,
        lessThan(t.getCenter(find.text('Export')).dx - 40),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      expect(find.text('As text'), findsNothing);
      expect(find.text('Export'), findsOneWidget);
    },
  );

  testWidgets('a right click shows no preview', (t) async {
    await page(
      t,
      Center(
        child: GlassContextMenu(
          items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
          preview: const SizedBox(key: Key('preview'), width: 200, height: 200),
          child: const SizedBox(width: 100, height: 40, child: Text('Photo')),
        ),
      ),
    );
    await click(t, t.getCenter(find.text('Photo')), button: kSecondaryButton);
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.byKey(const Key('preview')), findsNothing);
  });

  testWidgets('light turns dark with a menu open, and the menu stays', (
    t,
  ) async {
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await page(
      t,
      Center(
        child: GlassMenu(
          semanticLabel: 'File',
          items: [GlassMenuItem(label: 'New', onPressed: () {})],
          child: const SizedBox(width: 60, height: 24, child: Text('File')),
        ),
      ),
    );
    await click(t, t.getCenter(find.text('File')));
    await t.pumpAndSettle();
    final light = await see(t), at = t.getRect(find.text('New'));
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await t.pumpAndSettle();
    expect(t.getRect(find.text('New')), at);
    expect((await see(t)).changed(light).contains(at.center), isTrue);
  });
}
