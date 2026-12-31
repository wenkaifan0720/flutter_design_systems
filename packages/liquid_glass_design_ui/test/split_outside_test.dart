import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A popover on the page of a tab view with a sidebar, against SwiftUI's on the iPadOS 27.2 simulator, an iPad Pro 13-inch in landscape:
// a tap anywhere beside it closes it, in the sidebar too, and does nothing else. With a Mac's sizes the click is the page's too, as with
// AppKit's. The split view lies in a closed sheet, as an app's screen does under the sheets it opens: Flutter then counts every menu on it as the sheet's, one group of tap
// regions, so only what the popover lays over the window can take a tap beside it.
void main() {
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  Future<void> pad(WidgetTester t, Widget home) async {
    t.view
      ..physicalSize = const Size(1376, 1032)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(child: child!),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  Widget app(List<int> chosen, List<bool> asked, {bool menu = false}) {
    var value = 1;
    var open = false;
    return StatefulBuilder(
      builder: (context, setState) => GlassSheet(
        open: false,
        content: (context) => const SizedBox(),
        child: GlassSplitView.tabs(
          sidebar: GlassSidebar<int>.tabs(
            value: value,
            onChanged: (v) {
              chosen.add(v);
              setState(() => value = v);
            },
            sections: [
              GlassSidebarSection(
                items: [
                  for (final (i, name) in names.indexed)
                    GlassSidebarItem(
                      value: i,
                      icon: const SizedBox.square(dimension: 24),
                      label: Text(name),
                    ),
                ],
              ),
            ],
          ),
          detail: Stack(
            children: [
              // Nothing on the page under the sidebar's glass takes a tap, as on Stint's pages.
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Color(0xFFF2F2F7)),
                ),
              ),
              if (menu)
                Positioned(
                  top: 20,
                  right: 200,
                  child: GlassMenu(
                    items: [GlassMenuItem(label: 'Inside', onPressed: () {})],
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Text('Theme'),
                    ),
                  ),
                ),
              Positioned(
                top: 20,
                right: 40,
                child: GlassPopover(
                  open: open,
                  onOpenChanged: (o) {
                    asked.add(o);
                    setState(() => open = o);
                  },
                  content: (context) => const SizedBox(
                    width: 300,
                    height: 200,
                    child: Text('Inside'),
                  ),
                  child: GlassButton(
                    onPressed: () => setState(() => open = true),
                    child: const Text('Filters'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets(
    'a tap in the sidebar beside it closes it, and a place there is chosen on a Mac alone',
    (t) async {
      final chosen = <int>[], asked = <bool>[];
      await pad(t, app(chosen, asked));
      final kind = defaultTargetPlatform == TargetPlatform.macOS
          ? PointerDeviceKind.mouse
          : PointerDeviceKind.touch;
      for (final at in [
        const Offset(140, 700),
        t.getCenter(find.text('Time')),
      ]) {
        await t.tap(find.text('Filters'), kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Inside'), findsOneWidget);
        await t.tapAt(at, kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Inside'), findsNothing, reason: 'tapped at $at');
      }
      expect(asked, [false, false]);
      expect(
        chosen,
        // AppKit's popover: the click that closes it is the page's too.
        defaultTargetPlatform == TargetPlatform.macOS ? [2] : isEmpty,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'a menu on the page closes the same way',
    (t) async {
      final chosen = <int>[], asked = <bool>[];
      await pad(t, app(chosen, asked, menu: true));
      // A Mac's menu for a mouse, an iPad's for a finger.
      final kind = defaultTargetPlatform == TargetPlatform.macOS
          ? PointerDeviceKind.mouse
          : PointerDeviceKind.touch;
      for (final at in [
        const Offset(140, 700),
        t.getCenter(find.text('Time')),
      ]) {
        await t.tap(find.text('Theme'), kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Inside'), findsOneWidget);
        await t.tapAt(at, kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Inside'), findsNothing, reason: 'tapped at $at');
      }
      expect(chosen, isEmpty);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('a tap on the page beside it closes it too', (t) async {
    final chosen = <int>[], asked = <bool>[];
    await pad(t, app(chosen, asked));
    await t.tap(find.text('Filters'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(600, 700));
    await t.pumpAndSettle();
    expect(find.text('Inside'), findsNothing);
    expect(asked, [false]);
  });
}
