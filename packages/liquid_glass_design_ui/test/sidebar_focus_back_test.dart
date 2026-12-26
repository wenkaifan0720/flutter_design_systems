import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// The chosen place of a tab view's sidebar lies on the accent only while the keyboard brought it there. A menu that shuts after a click
// gives the keyboard back to what had it, a place clicked before it opened: that is no key coming to the sidebar, and the place stays grey.
late WidgetTester t0;

void main() {
  const names = ['Today', 'Tasks', 'Time', 'Settings'];
  // On the accent: the chosen place of the column in use.
  bool accent(String name) =>
      GlassSplitView.activeOf(t0.element(find.text(name)));

  Future<void> show(WidgetTester t, TargetPlatform platform) async {
    t0 = t;
    t.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var value = 0;
    GlassMenu menu(String label) => GlassMenu(
      semanticLabel: label,
      items: [
        GlassMenuItem(label: '$label one', onSelected: () {}),
        GlassMenuItem(label: '$label two', onSelected: () {}),
      ],
      child: const SizedBox.square(dimension: 16),
    );
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.ltr,
          child: RawPlatformScope(
            platform: platform,
            child: GlassScope(child: child!),
          ),
        ),
        home: StatefulBuilder(
          builder: (context, setState) => GlassSplitView.tabs(
            sidebar: GlassSidebar<int>.tabs(
              value: value,
              onChanged: (v) => setState(() => value = v),
              buttons: [menu('More')],
              sections: [
                GlassSidebarSection(
                  items: [
                    for (final (i, name) in names.indexed)
                      GlassSidebarItem(
                        value: i,
                        icon: const SizedBox.square(dimension: 20),
                        label: Text(name),
                      ),
                  ],
                ),
              ],
            ),
            detail: Center(child: menu('Page')),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  for (final (device, platform, kind) in [
    ('a Mac', TargetPlatform.macOS, PointerDeviceKind.mouse),
    ('an iPad', TargetPlatform.iOS, PointerDeviceKind.touch),
  ]) {
    for (final (from, menu) in [
      ("the sidebar's head", 'More'),
      ('the page', 'Page'),
    ]) {
      testWidgets(
        'on $device a menu from $from that shuts after a click leaves the clicked place grey',
        (t) async {
          await show(t, platform);
          await t.tap(find.text('Tasks'), kind: kind);
          await t.pumpAndSettle();
          expect(accent('Tasks'), isFalse);
          // Shut by a row of it, and by a click beside it.
          for (final shut in [find.text('$menu two'), null]) {
            await t.tap(find.bySemanticsLabel(menu).first, kind: kind);
            await t.pumpAndSettle();
            expect(find.text('$menu one'), findsOneWidget);
            shut == null
                ? await t.tapAt(const Offset(1300, 860), kind: kind)
                : await t.tap(shut, kind: kind);
            await t.pumpAndSettle();
            expect(find.text('$menu one'), findsNothing);
            expect(accent('Tasks'), isFalse);
          }
          // The keyboard still brings it to the accent.
          await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          for (var i = 0; i < 8 && !accent('Tasks'); i++) {
            await t.sendKeyEvent(LogicalKeyboardKey.tab);
            await t.pumpAndSettle();
          }
          await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          expect(accent('Tasks'), isTrue);
        },
      );
    }
  }
}
