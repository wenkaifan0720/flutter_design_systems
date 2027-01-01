import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/suggestions.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope, RawTreeController;

import 'scene.dart';

// A picture before a row's words, such as a face or an app's icon, keeps its proportions however little room the row has for it.
void main() {
  const phone = Size(402, 874), pad = Size(834, 1210), mac = Size(1440, 900);
  const picture = Key('picture');
  // Larger than the room in any of the rows.
  const drawn = SizedBox(key: picture, width: 60, height: 45);

  Future<void> show(WidgetTester t, Size size, Widget child) async {
    await ready(t, size: size);
    await t.pumpWidget(
      RawPlatformScope(
        platform: size == mac ? TargetPlatform.macOS : TargetPlatform.iOS,
        child: MediaQuery(
          data: MediaQueryData(size: size),
          child: GlassApp(debugShowCheckedModeBanner: false, home: child),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  void keeps(WidgetTester t, {double most = 60}) {
    final seen = t.getRect(find.byKey(picture).last);
    expect(seen.width / seen.height, closeTo(60 / 45, .01));
    expect(seen.width, inInclusiveRange(12, most));
  }

  final rows = [
    GlassMenuItem(label: 'Quill', icon: drawn, onPressed: () {}),
    GlassMenuItem(label: 'Tally', onPressed: () {}),
  ];
  for (final (size, most) in [(phone, 30.0), (pad, 30.0), (mac, 16.0)]) {
    testWidgets('in a menu on ${size.width}', (t) async {
      await show(
        t,
        size,
        Center(
          child: Builder(
            builder: (context) => GlassButton(
              onPressed: () => showGlassMenu(context, items: rows),
              child: const Text('Give'),
            ),
          ),
        ),
      );
      await t.tap(
        find.text('Give'),
        kind: size == mac ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
      );
      await t.pumpAndSettle();
      keeps(t, most: most);
    });

    testWidgets('in a list and a tree on ${size.width}', (t) async {
      final files = RawTreeController<String>(
        roots: const ['Walks'],
        childrenOf: (_) => const [],
      );
      addTearDown(files.dispose);
      await show(
        t,
        size,
        const Column(
          children: [
            GlassListSection(
              children: [GlassListRow(title: Text('Tally'), leading: drawn)],
            ),
          ],
        ),
      );
      keeps(t);
      await show(
        t,
        size,
        Column(
          children: [
            GlassTree<String>(
              controller: files,
              labelOf: (name) => name,
              iconOf: (_) => drawn,
              semanticLabel: 'Files',
            ),
          ],
        ),
      );
      keeps(t);
    });

    testWidgets('among the commands of a palette on ${size.width}', (t) async {
      await show(
        t,
        size,
        Center(
          child: SizedBox(
            width: 340,
            height: 400,
            child: GlassCommandPalette(
              autofocus: false,
              commands: [
                GlassCommand(label: 'Open', icon: drawn, onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      keeps(t, most: 30);
    });
  }

  for (final size in [phone, pad]) {
    testWidgets('in the menu of what is held on ${size.width}', (t) async {
      await show(
        t,
        size,
        Center(
          child: GlassContextMenu(
            items: rows,
            child: const SizedBox.square(dimension: 120),
          ),
        ),
      );
      await t.longPress(find.byType(GlassContextMenu));
      await t.pumpAndSettle();
      keeps(t, most: 30);
    });
  }

  for (final (size, tabs) in [(pad, false), (pad, true), (mac, false)]) {
    testWidgets('in a sidebar${tabs ? ' of tabs' : ''} on ${size.width}', (
      t,
    ) async {
      const sections = [
        GlassSidebarSection(
          items: [
            GlassSidebarItem(value: 0, icon: drawn, label: Text('Tally')),
          ],
        ),
      ];
      await show(
        t,
        size,
        tabs
            ? GlassSplitView.tabs(
                columns: GlassSplitColumns.all,
                sidebar: GlassSidebar<int>.tabs(
                  value: 0,
                  onChanged: (_) {},
                  sections: sections,
                ),
                detail: const SizedBox.expand(),
              )
            : GlassSplitView(
                columns: GlassSplitColumns.all,
                sidebar: GlassSidebar<int>(
                  value: 0,
                  onChanged: (_) {},
                  sections: sections,
                ),
                detail: const SizedBox.expand(),
              ),
      );
      keeps(t, most: 30);
    });
  }

  for (final kind in SuggestionKind.values) {
    testWidgets('in a list of suggestions, ${kind.name}', (t) async {
      await show(
        t,
        phone,
        Center(
          child: SizedBox(
            width: 300,
            child: SuggestionRow(
              kind: kind,
              label: 'Tally',
              states: const {},
              icon: drawn,
              icons: true,
            ),
          ),
        ),
      );
      keeps(t, most: 30);
    });
  }

  // On a Mac.
  Future<TestPointer> mouseOver(WidgetTester t, Finder at) async {
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await t.sendEventToBinding(mouse.hover(t.getCenter(at)));
    await t.pump();
    return mouse;
  }

  // How many rows are filled, and with them what the first one is.
  int marked(WidgetTester t) => t
      .widgetList<DecoratedBox>(
        find.ancestor(
          of: find.text('Quill'),
          matching: find.byType(DecoratedBox),
        ),
      )
      .where(
        (box) => switch (box.decoration) {
          ShapeDecoration(:final color?) => color.b > .9 && color.r < .4,
          _ => false,
        },
      )
      .length;

  // A click on a control reaches a page with a screen reader's tree as that reader's tap, on the web.
  testWidgets(
    'a click with a screen reader on leaves the first row of a menu as it is; the reader itself and a key mark it',
    (t) async {
      final heard = t.ensureSemantics();
      for (final how in ['click', 'reader', 'key']) {
        await ready(t, size: mac);
        await t.pumpWidget(
          RawPlatformScope(
            key: ValueKey(how),
            platform: TargetPlatform.macOS,
            child: MediaQuery(
              data: const MediaQueryData(size: mac, accessibleNavigation: true),
              child: GlassApp(
                debugShowCheckedModeBanner: false,
                home: Center(
                  child: Builder(
                    builder: (context) => GlassButton(
                      autofocus: how == 'key',
                      onPressed: () => showGlassMenu(context, items: rows),
                      child: const Text('Give'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        TestPointer? mouse;
        if (how == 'click') mouse = await mouseOver(t, find.text('Give'));
        if (how == 'key') {
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
        } else {
          t.semantics.tap(find.semantics.byLabel('Give'));
        }
        await t.pumpAndSettle();
        expect(marked(t), how == 'click' ? 0 : 1, reason: how);
        if (mouse != null) await t.sendEventToBinding(mouse.removePointer());
      }
      heard.dispose();
    },
  );

  testWidgets(
    "a press on a button that shows its row's menu leaves the first row of it as it is, a key marks it",
    (t) async {
      for (final keys in [false, true]) {
        await show(
          t,
          mac,
          Center(
            key: ValueKey(keys),
            child: GlassContextMenu(
              items: rows,
              child: SizedBox(
                width: 200,
                height: 60,
                child: Builder(
                  builder: (context) => GlassButton(
                    autofocus: keys,
                    onPressed: () => GlassContextMenu.showBelow(context),
                    child: const Text('More'),
                  ),
                ),
              ),
            ),
          ),
        );
        if (keys) {
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
        } else {
          await t.tap(find.text('More'), kind: PointerDeviceKind.mouse);
        }
        await t.pumpAndSettle();
        expect(find.text('Tally'), findsOneWidget);
        expect(marked(t), keys ? 1 : 0);
      }
    },
  );
}
