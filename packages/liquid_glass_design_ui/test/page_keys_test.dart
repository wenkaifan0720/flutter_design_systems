import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPageKeys;

import 'scene.dart';

// What a browser's keys are to [WidgetsApp] (its `_defaultWebShortcuts`).
const _inBrowser = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.space): PrioritizedIntents(
    orderedIntents: [
      ActivateIntent(),
      ScrollIntent(
        direction: AxisDirection.down,
        type: ScrollIncrementType.page,
      ),
    ],
  ),
  SingleActivator(LogicalKeyboardKey.enter): ButtonActivateIntent(),
  SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
  SingleActivator(LogicalKeyboardKey.tab): NextFocusIntent(),
  SingleActivator(LogicalKeyboardKey.arrowUp): ScrollIntent(
    direction: AxisDirection.up,
  ),
  SingleActivator(LogicalKeyboardKey.arrowDown): ScrollIntent(
    direction: AxisDirection.down,
  ),
  SingleActivator(LogicalKeyboardKey.pageUp): ScrollIntent(
    direction: AxisDirection.up,
    type: ScrollIncrementType.page,
  ),
  SingleActivator(LogicalKeyboardKey.pageDown): ScrollIntent(
    direction: AxisDirection.down,
    type: ScrollIncrementType.page,
  ),
};

// Page Up, Page Down, Home and End scroll a page of the app's own on any route, and in a browser Space and the arrows do. What lies over the
// page, and a control with the keyboard, keep them.
void main() {
  SceneBinding.instance;
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  const both = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.iOS,
  });
  late ScrollController page;
  late BuildContext at;

  Future<void> show(
    WidgetTester t, {
    Widget? top,
    bool web = false,
    Widget Function(Widget list)? round,
  }) async {
    RawPageKeys.onWeb = web;
    addTearDown(() => RawPageKeys.onWeb = kIsWeb);
    await ready(t, size: const Size(1200, 800));
    page = ScrollController();
    addTearDown(page.dispose);
    final list = Column(
      children: [
        ?top,
        Expanded(
          child: ListView(
            controller: page,
            children: [
              for (var i = 0; i < 80; i++)
                SizedBox(height: 60, child: Text('Row $i')),
            ],
          ),
        ),
      ],
    );
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        // A route of the app's own.
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => GlassHost(child: child!),
        shortcuts: web ? _inBrowser : null,
        home: Builder(
          builder: (context) {
            at = context;
            return round?.call(list) ?? list;
          },
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<double> key(
    WidgetTester t,
    LogicalKeyboardKey key, {
    bool shift = false,
  }) async {
    if (shift) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(key);
    if (shift) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pumpAndSettle();
    return page.offset;
  }

  const keys = [
    LogicalKeyboardKey.pageDown,
    LogicalKeyboardKey.end,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.arrowDown,
  ];

  for (final split in [false, true]) {
    testWidgets(
      'they scroll ${split ? 'the page of a split view' : 'a page'}',
      (t) async {
        Widget Function(Widget list)? round = !split
            ? null
            : (list) => GlassSplitView(
                sidebar: GlassSidebar<int>(
                  value: 0,
                  onChanged: (_) {},
                  sections: const [
                    GlassSidebarSection(
                      items: [
                        GlassSidebarItem(
                          value: 0,
                          icon: SizedBox.square(dimension: 16),
                          label: Text('Inbox'),
                        ),
                        GlassSidebarItem(
                          value: 1,
                          icon: SizedBox.square(dimension: 16),
                          label: Text('Sent'),
                        ),
                      ],
                    ),
                  ],
                ),
                detail: list,
              );
        for (final web in [false, true]) {
          await show(t, web: web, round: round);
          final down = await key(t, LogicalKeyboardKey.pageDown);
          expect(down, greaterThan(400));
          expect(await key(t, LogicalKeyboardKey.pageUp), 0);
          expect(
            await key(t, LogicalKeyboardKey.end),
            page.position.maxScrollExtent,
          );
          expect(await key(t, LogicalKeyboardKey.home), 0);
          final space = await key(t, LogicalKeyboardKey.space);
          expect(space, web ? down : 0);
          expect(await key(t, LogicalKeyboardKey.space, shift: true), 0);
          final arrow = await key(t, LogicalKeyboardKey.arrowDown);
          expect(arrow, web ? inExclusiveRange(20, 100) : 0);
          await t.pumpWidget(const SizedBox());
        }
      },
      variant: mac,
    );
  }

  // The bar has a strip of its own for a tap on the status bar, which has no list.
  testWidgets('they scroll a page under a bar', (t) async {
    await show(
      t,
      web: true,
      round: (list) => Stack(
        children: [
          list,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassNavigationBar(
              title: const Text('Inbox'),
              controller: page,
            ),
          ),
        ],
      ),
    );
    expect(await key(t, LogicalKeyboardKey.space), greaterThan(400));
    expect(await key(t, LogicalKeyboardKey.pageUp), 0);
    expect(await key(t, LogicalKeyboardKey.arrowDown), greaterThan(20));
  }, variant: both);

  testWidgets('not under a sheet, an alert, a popover or a menu', (t) async {
    var open = false;
    late StateSetter set;
    Widget over(String what) => StatefulBuilder(
      builder: (context, setState) {
        set = setState;
        const button = SizedBox(width: 90, height: 30, child: Text('Open'));
        return switch (what) {
          'sheet' => GlassSheet(
            open: open,
            onOpenChanged: (to) => setState(() => open = to),
            content: (context) => const SizedBox(height: 200),
            child: button,
          ),
          'popover' => GlassPopover(
            open: open,
            onOpenChanged: (to) => setState(() => open = to),
            content: (context) => const SizedBox(width: 200, height: 100),
            child: button,
          ),
          'menu' => GlassMenu(
            items: [
              for (final name in ['Copy', 'Share'])
                GlassMenuItem(label: name, onPressed: () {}),
            ],
            child: button,
          ),
          _ => button,
        };
      },
    );
    for (final what in ['sheet', 'popover', 'menu', 'alert']) {
      for (final k in keys) {
        // Anew for each key: Space chooses a row of the menu, which shuts it.
        open = false;
        await show(t, web: true, top: over(what));
        if (what == 'alert') {
          showGlassAlert(
            at,
            title: 'Delete?',
            actions: [GlassAlertAction(label: 'Cancel', onPressed: () {})],
          ).ignore();
        } else if (what == 'menu') {
          await t.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
        } else {
          set(() => open = true);
        }
        await t.pumpAndSettle();
        expect(await key(t, k), 0, reason: 'under a $what: ${k.keyLabel}');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
      }
    }
  }, variant: both);

  testWidgets('a field, a slider and a list with a choice keep their own', (
    t,
  ) async {
    var volume = .5, mail = 0;
    final parts = <String, Widget>{
      'field': const GlassTextField(),
      'slider': StatefulBuilder(
        builder: (context, set) => GlassSlider(
          value: volume,
          onChanged: (to) => set(() => volume = to),
        ),
      ),
      'list': SizedBox(
        height: 200,
        child: StatefulBuilder(
          builder: (context, set) => GlassSidebar<int>(
            value: mail,
            onChanged: (to) => set(() => mail = to),
            sections: [
              GlassSidebarSection(
                items: [
                  for (var i = 0; i < 4; i++)
                    GlassSidebarItem(
                      value: i,
                      icon: const SizedBox.square(dimension: 16),
                      label: Text('Place $i'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    };
    for (final MapEntry(key: name, value: part) in parts.entries) {
      await show(t, web: true, top: SizedBox(width: 300, child: part));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(await key(t, LogicalKeyboardKey.arrowDown), 0, reason: name);
      if (name == 'field') {
        for (final k in keys) {
          expect(await key(t, k), 0, reason: '$name: ${k.keyLabel}');
        }
      }
      await t.pumpWidget(const SizedBox());
    }
    expect(volume, lessThan(.5));
  }, variant: mac);
}
