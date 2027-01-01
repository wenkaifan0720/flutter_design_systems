import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// On a Mac a click on a button, or on what opens a menu, leaves the keyboard with the list that has it: its chosen row stays blue, and the
// arrows go on from there.
void main() {
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  for (final tabs in [false, true]) {
    final kind = tabs ? "a tab view's sidebar" : 'a sidebar';
    bool blue(WidgetTester t, String name) =>
        GlassSplitView.activeOf(t.element(find.text(name)));

    Future<void> click(WidgetTester t, Finder on) async {
      await t.tap(on, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
    }

    late int value;
    Future<void> show(WidgetTester t) async {
      t.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      value = 0;
      List<GlassMenuItem> items(String label) => [
        GlassMenuItem(label: '$label one', onPressed: () {}),
        GlassMenuItem(label: '$label two', onPressed: () {}),
      ];
      GlassMenu menu(String label) => GlassMenu(
        semanticLabel: label,
        items: items(label),
        child: const SizedBox.square(dimension: 16),
      );
      await t.pumpWidget(
        GlassApp(
          builder: (context, child) => RawPlatformScope(
            platform: TargetPlatform.macOS,
            child: GlassScope(child: child!),
          ),
          home: StatefulBuilder(
            builder: (context, setState) {
              final sections = [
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
              ];
              void choose(int v) => setState(() => value = v);
              final page = Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  menu('Page'),
                  GlassButton(onPressed: () {}, child: const Text('Press')),
                  const SizedBox(
                    width: 300,
                    child: GlassTextField(semanticLabel: 'Field'),
                  ),
                ],
              );
              return tabs
                  ? GlassSplitView.tabs(
                      sidebar: GlassSidebar<int>.tabs(
                        value: value,
                        onChanged: choose,
                        buttons: [menu('More')],
                        sections: sections,
                      ),
                      detail: page,
                    )
                  : GlassSplitView(
                      sidebar: GlassSidebar<int>(
                        value: value,
                        onChanged: choose,
                        actions: [
                          GlassBarItem.menu(
                            icon: const SizedBox.square(dimension: 16),
                            semanticLabel: 'More',
                            menu: items('More'),
                          ),
                        ],
                        sections: sections,
                      ),
                      detail: page,
                    );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    for (final label in ['More', 'Page']) {
      for (final (way, shut) in [
        ('Escape', null),
        ('a row of it', 'two'),
        ('a click beside it', 'beside'),
      ]) {
        testWidgets('$kind stays blue under the menu $label, shut by $way', (
          t,
        ) async {
          await show(t);
          await click(t, find.text('Tasks'));
          expect(blue(t, 'Tasks'), isTrue);
          await click(t, find.bySemanticsLabel(label).first);
          expect(find.text('$label one'), findsOneWidget);
          expect(blue(t, 'Tasks'), isTrue);
          switch (shut) {
            case null:
              await t.sendKeyEvent(LogicalKeyboardKey.escape);
            case 'two':
              await t.tap(
                find.text('$label two'),
                kind: PointerDeviceKind.mouse,
              );
            default:
              await t.tapAt(
                const Offset(1300, 860),
                kind: PointerDeviceKind.mouse,
              );
          }
          await t.pumpAndSettle();
          expect(find.text('$label one'), findsNothing);
          expect(blue(t, 'Tasks'), isTrue);
          await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await t.pumpAndSettle();
          expect(names[value], 'Time');
          expect(blue(t, 'Time'), isTrue);
        });
      }
    }

    testWidgets(
      '$kind is grey while a field has the keyboard, and blue as its chosen place is clicked',
      (t) async {
        await show(t);
        await click(t, find.text('Tasks'));
        await click(t, find.text('Press'));
        expect(blue(t, 'Tasks'), isTrue);
        await click(t, find.byType(EditableText));
        expect(blue(t, 'Tasks'), isFalse);
        await click(t, find.text('Tasks'));
        expect(blue(t, 'Tasks'), isTrue);
      },
    );

    testWidgets(
      '$kind is grey once Tab has gone on, in a menu opened there too',
      (t) async {
        await show(t);
        await click(t, find.text('Tasks'));
        for (var i = 0; i < 8 && blue(t, 'Tasks'); i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pumpAndSettle();
        }
        expect(blue(t, 'Tasks'), isFalse);
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pumpAndSettle();
        expect(blue(t, 'Tasks'), isFalse);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(blue(t, 'Tasks'), isFalse);
      },
    );
  }

  testWidgets(
    'with three columns a click on a button over the list leaves the sidebar blue, one on a row takes it',
    (t) async {
      t.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      var place = 0, mail = 0;
      await t.pumpWidget(
        GlassApp(
          builder: (context, child) => RawPlatformScope(
            platform: TargetPlatform.macOS,
            child: GlassScope(child: child!),
          ),
          home: StatefulBuilder(
            builder: (context, setState) => GlassSplitView(
              sidebar: GlassSidebar<int>(
                value: place,
                onChanged: (v) => setState(() => place = v),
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
              content: Column(
                children: [
                  GlassButton(onPressed: () {}, child: const Text('Sort')),
                  for (final i in [0, 1])
                    GlassListRow(
                      title: Text('Mail $i'),
                      selected: mail == i,
                      onTap: () => setState(() => mail = i),
                    ),
                ],
              ),
              detail: const SizedBox(),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      bool blue(String name) =>
          GlassSplitView.activeOf(t.element(find.text(name)));
      Future<void> click(String name) async {
        await t.tap(find.text(name), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
      }

      await click('Tasks');
      expect((blue('Tasks'), blue('Mail 0')), (true, false));
      await click('Sort');
      expect((blue('Tasks'), blue('Mail 0')), (true, false));
      await click('Mail 1');
      expect((blue('Tasks'), blue('Mail 1')), (false, true));
      await click('Time');
      expect((blue('Time'), blue('Mail 1')), (true, false));
    },
  );
}
